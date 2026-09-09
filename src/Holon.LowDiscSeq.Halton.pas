unit Holon.LowDiscSeq.Halton;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

interface

uses
  SysUtils, Holon.LowDiscSeq.Interfaces, Holon.LowDiscSeq.Core,
  Holon.LowDiscSeq.VanDerCorput;

// The Halton sequence in ADimensions: axis i is a van der Corput sequence in
// the (i+1)th prime base (2, 3, 5, 7, ...), which is what makes successive
// axes low-correlated with each other. Limited to the first 100 primes --
// plenty for the low-to-moderate dimension counts this generator suits,
// since Halton's axes grow increasingly correlated at high prime bases
// without scrambling, which this unit does not implement.
function NewHaltonSequence(ADimensions: Integer): IQuasiRandomPointStream;

implementation

const
  FirstHundredPrimes: array[0..99] of Integer = (
    2, 3, 5, 7, 11, 13, 17, 19, 23, 29,
    31, 37, 41, 43, 47, 53, 59, 61, 67, 71,
    73, 79, 83, 89, 97, 101, 103, 107, 109, 113,
    127, 131, 137, 139, 149, 151, 157, 163, 167, 173,
    179, 181, 191, 193, 197, 199, 211, 223, 227, 229,
    233, 239, 241, 251, 257, 263, 269, 271, 277, 281,
    283, 293, 307, 311, 313, 317, 331, 337, 347, 349,
    353, 359, 367, 373, 379, 383, 389, 397, 401, 409,
    419, 421, 431, 433, 439, 443, 449, 457, 461, 463,
    467, 479, 487, 491, 499, 503, 509, 521, 523, 541
  );

function NewHaltonSequence(ADimensions: Integer): IQuasiRandomPointStream;
var
  Axes: array of IQuasiRandomSequence;
  i: Integer;
begin
  if (ADimensions < 1) or (ADimensions > Length(FirstHundredPrimes)) then
    raise Exception.CreateFmt(
      'Halton dimension count must be 1..%d, got %d',
      [Length(FirstHundredPrimes), ADimensions]);
  SetLength(Axes, ADimensions);
  for i := 0 to ADimensions - 1 do
    Axes[i] := NewVanDerCorput(FirstHundredPrimes[i]);
  Result := NewPointStream(Axes);
end;

end.
