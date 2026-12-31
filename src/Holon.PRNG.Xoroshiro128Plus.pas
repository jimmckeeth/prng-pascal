unit Holon.PRNG.Xoroshiro128Plus;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TXoroshiro128Plus }
  // Blackman and Vigna's xoroshiro128+ (the 2018 revision, shifts 24/16/37).
  // XOR, rotate, shift, rotate over two 64-bit words, with the output taken
  // before the state advances. Fast and well distributed, though the lowest
  // bits of the additive output are weak, so Next reports the high 32.
  TXoroshiro128Plus = class(TCustomPRNG)
  private
    FS0, FS1: UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    procedure Fill(var ABuffer: array of UInt32); override;
    // Inline, so Next (and any caller holding the concrete class) does not pay
    // a second call on top of the virtual one.
    function Next64: UInt64; inline;
  end;

implementation

constructor TXoroshiro128Plus.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetSeed(ASeed);
end;

procedure TXoroshiro128Plus.SetSeed(ASeed: UInt64);
var
  S: UInt64;
begin
  // Vigna's own advice: expand the seed with SplitMix64 rather than dropping a
  // counter straight into the state.
  S := ASeed;
  FS0 := SplitMix64(S);
  FS1 := SplitMix64(S);
  if (FS0 or FS1) = 0 then
    FS0 := 1;
end;

function TXoroshiro128Plus.Next64: UInt64;
var
  S0, S1: UInt64;
begin
  S0 := FS0;
  {$IFDEF PRNG_TRACE}TraceValue('S0 := FS0;', UInt64(S0));{$ENDIF}
  S1 := FS1;
  {$IFDEF PRNG_TRACE}TraceValue('S1 := FS1;', UInt64(S1));{$ENDIF}
  Result := S0 + S1;
  {$IFDEF PRNG_TRACE}TraceValue('Result := S0 + S1;', UInt64(Result));{$ENDIF}
  S1 := S1 xor S0;
  {$IFDEF PRNG_TRACE}TraceValue('S1 := S1 xor S0;', UInt64(S1));{$ENDIF}
  FS0 := RotL64(S0, 24) xor S1 xor (S1 shl 16);
  {$IFDEF PRNG_TRACE}TraceValue('FS0 := RotL64(S0, 24) xor S1 xor (S1 shl 16);', UInt64(FS0));{$ENDIF}
  FS1 := RotL64(S1, 37);
  {$IFDEF PRNG_TRACE}TraceValue('FS1 := RotL64(S1, 37);', UInt64(FS1));{$ENDIF}
end;

function TXoroshiro128Plus.Next: UInt32;
begin
  Result := UInt32(Next64 shr 32);
  {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32(Next64 shr 32);', UInt64(Result));{$ENDIF}
end;

procedure TXoroshiro128Plus.Fill(var ABuffer: array of UInt32);
var
  i: Integer;
  S0, S1: UInt64;
begin
  // The same draws as repeated Next calls, with the state held in locals across
  // the loop and no per-draw virtual call.
  S0 := FS0;
  S1 := FS1;
  for i := 0 to High(ABuffer) do
  begin
    ABuffer[i] := UInt32((S0 + S1) shr 32);
    S1 := S1 xor S0;
    S0 := RotL64(S0, 24) xor S1 xor (S1 shl 16);
    S1 := RotL64(S1, 37);
  end;
  FS0 := S0;
  FS1 := S1;
end;

end.
