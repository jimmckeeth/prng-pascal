unit Holon.PRNG.MT19937;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TMersenneTwister }
  // MT19937, Matsumoto and Nishimura's twisted generalised feedback shift
  // register. Period 2^19937 - 1. The state is 624 words, regenerated in a
  // block by Twist and then tempered one word at a time on the way out.
  TMersenneTwister = class(TCustomPRNG)
  private
    // A fixed array, not a dynamic one, so indexing skips a pointer load. 624
    // is MTN below; a const cannot be shared from the implementation section.
    FMT: array[0..623] of UInt32;
    FIndex: Integer;
    procedure Twist;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
  end;

implementation

const
  MTN = 624;
  MTM = 397;
  MatrixA = UInt32($9908B0DF);
  UpperMask = UInt32($80000000);
  LowerMask = UInt32($7FFFFFFF);

constructor TMersenneTwister.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetSeed(ASeed);
end;

procedure TMersenneTwister.SetSeed(ASeed: UInt64);
var
  i: Integer;
begin
  // Knuth's initialiser, as in the reference init_genrand().
  FMT[0] := UInt32(ASeed);
  for i := 1 to MTN - 1 do
    FMT[i] := UInt32(1812433253 * (FMT[i - 1] xor (FMT[i - 1] shr 30)) + UInt32(i));
  FIndex := MTN; // forces a Twist on the first Next
end;

procedure TMersenneTwister.Twist;
var
  i: Integer;
  Y: UInt32;
begin
  // The reference's three loops: i + 1 and i + MTM wrap at different points,
  // so splitting there removes both "mod MTN" from the inner loop. Each word
  // reads the same, already-updated neighbours as the single-loop form. The
  // MatrixA term is applied with a mask, -(Y and 1), instead of a branch on a
  // random bit.
  for i := 0 to MTN - MTM - 1 do
  begin
    Y := (FMT[i] and UpperMask) or (FMT[i + 1] and LowerMask);
    {$IFDEF PRNG_TRACE}TraceValue('Y := (FMT[i] and UpperMask) or (FMT[i + 1] and LowerMask);', UInt64(Y));{$ENDIF}
    FMT[i] := FMT[i + MTM] xor (Y shr 1) xor (MatrixA and UInt32(-Int32(Y and 1)));
    {$IFDEF PRNG_TRACE}TraceValue('FMT[i] := FMT[i + MTM] xor (Y shr 1) xor (MatrixA and UInt32(-Int32(Y and 1)));', UInt64(FMT[i]));{$ENDIF}
  end;
  for i := MTN - MTM to MTN - 2 do
  begin
    Y := (FMT[i] and UpperMask) or (FMT[i + 1] and LowerMask);
    {$IFDEF PRNG_TRACE}TraceValue('Y := (FMT[i] and UpperMask) or (FMT[i + 1] and LowerMask);', UInt64(Y));{$ENDIF}
    FMT[i] := FMT[i + MTM - MTN] xor (Y shr 1) xor (MatrixA and UInt32(-Int32(Y and 1)));
    {$IFDEF PRNG_TRACE}TraceValue('FMT[i] := FMT[i + MTM - MTN] xor (Y shr 1) xor (MatrixA and UInt32(-Int32(Y and 1)));', UInt64(FMT[i]));{$ENDIF}
  end;
  Y := (FMT[MTN - 1] and UpperMask) or (FMT[0] and LowerMask);
  {$IFDEF PRNG_TRACE}TraceValue('Y := (FMT[MTN - 1] and UpperMask) or (FMT[0] and LowerMask);', UInt64(Y));{$ENDIF}
  FMT[MTN - 1] := FMT[MTM - 1] xor (Y shr 1) xor (MatrixA and UInt32(-Int32(Y and 1)));
  {$IFDEF PRNG_TRACE}TraceValue('FMT[MTN - 1] := FMT[MTM - 1] xor (Y shr 1) xor (MatrixA and UInt32(-Int32(Y and 1)));', UInt64(FMT[MTN - 1]));{$ENDIF}
  FIndex := 0;
  {$IFDEF PRNG_TRACE}TraceValue('FIndex := 0;', UInt64(FIndex));{$ENDIF}
end;

function TMersenneTwister.Next: UInt32;
var
  Y: UInt32;
begin
  if FIndex >= MTN then
    Twist;
  Y := FMT[FIndex];
  {$IFDEF PRNG_TRACE}TraceValue('Y := FMT[FIndex];', UInt64(Y));{$ENDIF}
  Inc(FIndex);

  // Tempering: the raw recurrence is badly distributed in its low bits.
  Y := Y xor (Y shr 11);
  {$IFDEF PRNG_TRACE}TraceValue('Y := Y xor (Y shr 11);', UInt64(Y));{$ENDIF}
  Y := Y xor ((Y shl 7) and UInt32($9D2C5680));
  {$IFDEF PRNG_TRACE}TraceValue('Y := Y xor ((Y shl 7) and UInt32($9D2C5680));', UInt64(Y));{$ENDIF}
  Y := Y xor ((Y shl 15) and UInt32($EFC60000));
  {$IFDEF PRNG_TRACE}TraceValue('Y := Y xor ((Y shl 15) and UInt32($EFC60000));', UInt64(Y));{$ENDIF}
  Y := Y xor (Y shr 18);
  {$IFDEF PRNG_TRACE}TraceValue('Y := Y xor (Y shr 18);', UInt64(Y));{$ENDIF}
  Result := Y;
  {$IFDEF PRNG_TRACE}TraceValue('Result := Y;', UInt64(Result));{$ENDIF}
end;

end.
