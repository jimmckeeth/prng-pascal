unit Holon.PRNG.MT19937;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}
{$Q-}{$R-}

interface

uses
  SysUtils, Holon.PRNG.Core;

type
  { TMersenneTwister }
  // MT19937, Matsumoto and Nishimura's twisted generalised feedback shift
  // register. Period 2^19937 - 1. The state is 624 words, regenerated in a
  // block by Twist and then tempered one word at a time on the way out.
  TMersenneTwister = class(TCustomPRNG)
  private
    FMT: array of UInt32;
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
  SetLength(FMT, MTN);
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
  for i := 0 to MTN - 1 do
  begin
    Y := (FMT[i] and UpperMask) or (FMT[(i + 1) mod MTN] and LowerMask);
    FMT[i] := FMT[(i + MTM) mod MTN] xor (Y shr 1);
    if (Y and 1) <> 0 then
      FMT[i] := FMT[i] xor MatrixA;
  end;
  FIndex := 0;
end;

function TMersenneTwister.Next: UInt32;
var
  Y: UInt32;
begin
  if FIndex >= MTN then
    Twist;
  Y := FMT[FIndex];
  Inc(FIndex);

  // Tempering: the raw recurrence is badly distributed in its low bits.
  Y := Y xor (Y shr 11);
  Y := Y xor ((Y shl 7) and UInt32($9D2C5680));
  Y := Y xor ((Y shl 15) and UInt32($EFC60000));
  Y := Y xor (Y shr 18);
  Result := Y;
end;

end.
