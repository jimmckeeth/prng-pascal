unit Holon.PRNG.Xorshift;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TXorshift }
  // Marsaglia's xorshift: the state is repeatedly XORed with a shifted copy of
  // itself. Variant 0 is xorshift32 (13, 17, 5), variant 1 xorshift64
  // (13, 7, 17), variant 2 the four-word xorshift128. The 64-bit variant
  // reports its high 32 bits, which are the better-mixed half.
  TXorshift = class(TCustomPRNG)
  private
    FVariant: Integer;
    FX32: UInt32;
    FX64: UInt64;
    FS: array[0..3] of UInt32;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
  end;

implementation

constructor TXorshift.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  if AVariant > 2 then
    raise Exception.CreateFmt('Unknown xorshift variant %d', [AVariant]);
  FVariant := Integer(AVariant);
  SetSeed(ASeed);
end;

procedure TXorshift.SetSeed(ASeed: UInt64);
var
  i: Integer;
  S: UInt32;
  Any: Boolean;
begin
  case FVariant of
    0:
      begin
        FX32 := UInt32(ASeed);
        if FX32 = 0 then
          FX32 := 2463534242; // Marsaglia's suggested start
      end;
    1:
      begin
        FX64 := ASeed;
        if FX64 = 0 then
          FX64 := UInt64(88172645463325252);
      end;
  else
    S := UInt32(ASeed);
    Any := False;
    for i := 0 to 3 do
    begin
      FS[i] := SeedStep32(S);
      Any := Any or (FS[i] <> 0);
    end;
    if not Any then
      FS[0] := 1;
  end;
end;

function TXorshift.Next: UInt32;
var
  T: UInt32;
begin
  case FVariant of
    0:
      begin
        FX32 := FX32 xor (FX32 shl 13);
        {$IFDEF PRNG_TRACE}TraceValue('FX32 := FX32 xor (FX32 shl 13);', UInt64(FX32));{$ENDIF}
        FX32 := FX32 xor (FX32 shr 17);
        {$IFDEF PRNG_TRACE}TraceValue('FX32 := FX32 xor (FX32 shr 17);', UInt64(FX32));{$ENDIF}
        FX32 := FX32 xor (FX32 shl 5);
        {$IFDEF PRNG_TRACE}TraceValue('FX32 := FX32 xor (FX32 shl 5);', UInt64(FX32));{$ENDIF}
        Result := FX32;
        {$IFDEF PRNG_TRACE}TraceValue('Result := FX32;', UInt64(Result));{$ENDIF}
      end;
    1:
      begin
        FX64 := FX64 xor (FX64 shl 13);
        {$IFDEF PRNG_TRACE}TraceValue('FX64 := FX64 xor (FX64 shl 13);', UInt64(FX64));{$ENDIF}
        FX64 := FX64 xor (FX64 shr 7);
        {$IFDEF PRNG_TRACE}TraceValue('FX64 := FX64 xor (FX64 shr 7);', UInt64(FX64));{$ENDIF}
        FX64 := FX64 xor (FX64 shl 17);
        {$IFDEF PRNG_TRACE}TraceValue('FX64 := FX64 xor (FX64 shl 17);', UInt64(FX64));{$ENDIF}
        Result := UInt32(FX64 shr 32);
        {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32(FX64 shr 32);', UInt64(Result));{$ENDIF}
      end;
  else
    begin
      T := FS[0] xor (FS[0] shl 11);
      {$IFDEF PRNG_TRACE}TraceValue('T := FS[0] xor (FS[0] shl 11);', UInt64(T));{$ENDIF}
    end;
    FS[0] := FS[1];
    {$IFDEF PRNG_TRACE}TraceValue('FS[0] := FS[1];', UInt64(FS[0]));{$ENDIF}
    FS[1] := FS[2];
    {$IFDEF PRNG_TRACE}TraceValue('FS[1] := FS[2];', UInt64(FS[1]));{$ENDIF}
    FS[2] := FS[3];
    {$IFDEF PRNG_TRACE}TraceValue('FS[2] := FS[3];', UInt64(FS[2]));{$ENDIF}
    FS[3] := FS[3] xor (FS[3] shr 19) xor T xor (T shr 8);
    {$IFDEF PRNG_TRACE}TraceValue('FS[3] := FS[3] xor (FS[3] shr 19) xor T xor (T shr 8);', UInt64(FS[3]));{$ENDIF}
    Result := FS[3];
    {$IFDEF PRNG_TRACE}TraceValue('Result := FS[3];', UInt64(Result));{$ENDIF}
  end;
end;

end.
