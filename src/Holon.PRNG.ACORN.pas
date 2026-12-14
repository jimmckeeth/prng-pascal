unit Holon.PRNG.ACORN;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TACORN }
  // Additive COngruential Random Number generator. A ladder of k+1 values is
  // carried forward, each level accumulating the one below it:
  //   Y[n][0] := Y[n-1][0]                        (the seed, held constant)
  //   Y[n][m] := (Y[n][m-1] + Y[n-1][m]) mod M    for m = 1..k
  // The output is the top level. M is 2^60 and the seed is forced odd, which is
  // the condition for the full period.
  TACORN = class(TCustomPRNG)
  private
    FY: array of UInt64;
    FOrder: Integer;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AOrder: UInt64 = 10);
    function Next: UInt32; override;
    property Order: Integer read FOrder;
  end;

implementation

const
  AcornModulus = UInt64(1) shl 60;
  // The modulus is a power of two, so reducing is a mask. Spelled as a mask
  // rather than "mod" because Delphi does not make that substitution for
  // UInt64, and on 32-bit x86 each "mod" is a runtime-helper call.
  AcornMask = AcornModulus - 1;

constructor TACORN.Create(ASeed: UInt64; AOrder: UInt64);
begin
  inherited Create;
  if (AOrder < 1) or (AOrder > 64) then
    raise Exception.Create('Order must be between 1 and 64');
  FOrder := Integer(AOrder);
  SetLength(FY, FOrder + 1);
  SetSeed(ASeed);
end;

procedure TACORN.SetSeed(ASeed: UInt64);
var
  i: Integer;
  S: UInt64;
begin
  // Every level needs its own starting value. Filling the whole ladder with one
  // small seed leaves the low levels near zero, and since level m advances by
  // level m-1, the top level then barely moves for thousands of steps -- it
  // emits repeated values before it warms up.
  S := ASeed;
  for i := 0 to FOrder do
    FY[i] := SplitMix64(S) and AcornMask;
  FY[0] := FY[0] or 1;
end;

function TACORN.Next: UInt32;
var
  m: Integer;
  Prev: UInt64;
begin
  // Both operands are below 2^60, so the sum cannot overflow before the mask.
  // Prev carries level m-1 in a register instead of re-reading the array.
  Prev := FY[0];
  {$IFDEF PRNG_TRACE}TraceValue('Prev := FY[0];', UInt64(Prev));{$ENDIF}
  for m := 1 to FOrder do
  begin
    Prev := (FY[m] + Prev) and AcornMask;
    {$IFDEF PRNG_TRACE}TraceValue('Prev := (FY[m] + Prev) and AcornMask;', UInt64(Prev));{$ENDIF}
    FY[m] := Prev;
    {$IFDEF PRNG_TRACE}TraceValue('FY[m] := Prev;', UInt64(FY[m]));{$ENDIF}
  end;
  Result := UInt32(Prev shr 28); // top 32 of 60 bits; Prev is now FY[FOrder]
  {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32(Prev shr 28);', UInt64(Result));{$ENDIF}
end;

end.
