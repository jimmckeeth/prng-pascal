unit Holon.PRNG.KISS;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}
{$Q-}{$R-}

interface

uses
  SysUtils, Holon.PRNG.Core;

type
  { TKISS }
  // Marsaglia's KISS -- Keep It Simple, Stupid -- combines three independent
  // generators whose periods are coprime: a pair of multiply-with-carry halves
  // packed into one 32-bit word, a congruential generator, and a 3-shift
  // xorshift. Combining them lengthens the period far beyond any one part.
  TKISS = class(TCustomPRNG)
  private
    FZ, FW, FJsr, FJcong: UInt32;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
  end;

implementation

constructor TKISS.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetSeed(ASeed);
end;

procedure TKISS.SetSeed(ASeed: UInt64);
var
  S: UInt32;
begin
  S := UInt32(ASeed);
  // Each component needs its own word, and none of them may start at zero.
  FZ := SeedStep32(S);
  if FZ = 0 then FZ := 362436069;
  FW := SeedStep32(S);
  if FW = 0 then FW := 521288629;
  FJsr := SeedStep32(S);
  if FJsr = 0 then FJsr := 123456789;
  FJcong := SeedStep32(S);
end;

function TKISS.Next: UInt32;
var
  MWC: UInt32;
begin
  FZ := 36969 * (FZ and $FFFF) + (FZ shr 16);
  FW := 18000 * (FW and $FFFF) + (FW shr 16);
  MWC := (FZ shl 16) + FW;

  FJcong := 69069 * FJcong + 1234567;

  FJsr := FJsr xor (FJsr shl 17);
  FJsr := FJsr xor (FJsr shr 13);
  FJsr := FJsr xor (FJsr shl 5);

  Result := (MWC xor FJcong) + FJsr;
end;

end.
