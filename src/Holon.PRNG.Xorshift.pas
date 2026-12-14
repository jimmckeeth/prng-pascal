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
  T, X32: UInt32;
  X64: UInt64;
begin
  // Each branch works on locals and stores once: Delphi does not keep fields in
  // registers, so updating FX32 three times in place is three loads and stores.
  case FVariant of
    0:
      begin
        X32 := FX32;
        X32 := X32 xor (X32 shl 13);
        X32 := X32 xor (X32 shr 17);
        X32 := X32 xor (X32 shl 5);
        FX32 := X32;
        Result := X32;
      end;
    1:
      begin
        X64 := FX64;
        X64 := X64 xor (X64 shl 13);
        X64 := X64 xor (X64 shr 7);
        X64 := X64 xor (X64 shl 17);
        FX64 := X64;
        Result := UInt32(X64 shr 32);
      end;
  else
    T := FS[0] xor (FS[0] shl 11);
    X32 := FS[3];
    FS[0] := FS[1];
    FS[1] := FS[2];
    FS[2] := X32;
    X32 := X32 xor (X32 shr 19) xor T xor (T shr 8);
    FS[3] := X32;
    Result := X32;
  end;
end;

end.
