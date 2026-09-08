unit Holon.PRNG.MIXMAX;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}
{$Q-}{$R-}

interface

uses
  SysUtils, Holon.PRNG.Core;

type
  { TMIXMAX }
  // MIXMAX, a matrix-recursive generator built from a Kolmogorov C-system:
  // V := A * V mod (2^61 - 1), where A is chosen so the map has provably strong
  // mixing. This is the N = 17 parameter set from Savvidy's reference release
  // (SPECIALMUL = 36, i.e. m = 2^36 + 1, and SPECIAL = 0).
  //
  // The matrix is never formed. One pass over the vector applies it, carrying a
  // running partial sum of the old entries plus that sum rotated left by 36
  // bits within the 61-bit field, which is what multiplying by m = 2^36 + 1
  // amounts to. A pass fills the whole vector, so the cost is amortised over N
  // calls to Next.
  //
  // Matches the reference implementation's own output, including its habit of
  // handing out V[1] first and never re-reading V[0] after a pass.
  TMIXMAX = class(TCustomPRNG)
  private
    FV: array of UInt64;
    FSumTot: UInt64;
    FCounter: Integer;
    procedure Iterate;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    // The generator's native output: an integer in 1 .. 2^61 - 1.
    function NextRaw: UInt64;
  end;

implementation

const
  MixmaxN = 17;
  MixmaxBits = 61;
  MersBase = UInt64($1FFFFFFFFFFFFFFF); // 2^61 - 1
  SpecialMul = 36;
  SeedMult = UInt64(6364136223846793005); // Knuth line 26

// Payne's trick: fold the bits above 2^61 back down instead of dividing.
function ModMersenne(K: UInt64): UInt64; inline;
begin
  Result := (K and MersBase) + (K shr MixmaxBits);
end;

function ModAdd(A, B: UInt64): UInt64; inline;
begin
  Result := ModMersenne(A + B);
end;

// Multiply by 2^SPECIALMUL within the 61-bit field, which is a rotate.
function MulWU(K: UInt64): UInt64; inline;
begin
  Result := ((K shl SpecialMul) and MersBase) or (K shr (MixmaxBits - SpecialMul));
end;

constructor TMIXMAX.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetLength(FV, MixmaxN);
  SetSeed(ASeed);
end;

procedure TMIXMAX.SetSeed(ASeed: UInt64);
var
  i: Integer;
  L, Sum, Ovflow: UInt64;
begin
  // seed_spbox: a 64-bit LCG with a halfword swap, truncated into the field.
  L := ASeed;
  if L = 0 then
    L := 1; // the reference refuses a zero seed outright
  Sum := 0;
  Ovflow := 0;
  for i := 0 to MixmaxN - 1 do
  begin
    L := L * SeedMult;
    L := (L shl 32) xor (L shr 32);
    FV[i] := L and MersBase;
    Sum := Sum + FV[i];
    if Sum < FV[i] then
      Inc(Ovflow);
  end;
  FCounter := MixmaxN; // forces a pass on the first draw
  FSumTot := ModMersenne(ModMersenne(Sum) + (Ovflow shl 3));
end;

procedure TMIXMAX.Iterate;
var
  i: Integer;
  TempP, TempPO, TempV, Sum, Ovflow: UInt64;
begin
  TempV := FSumTot;
  FV[0] := TempV;
  Sum := TempV;
  Ovflow := 0;
  TempP := 0;
  for i := 1 to MixmaxN - 1 do
  begin
    TempPO := MulWU(TempP);
    TempP := ModAdd(TempP, FV[i]);
    TempV := ModMersenne(TempV + TempP + TempPO);
    FV[i] := TempV;
    // Deliberately a raw 64-bit accumulation; the overflows are counted and
    // folded back in at the end, which is cheaper than reducing every step.
    Sum := Sum + TempV;
    if Sum < TempV then
      Inc(Ovflow);
  end;
  FSumTot := ModMersenne(ModMersenne(Sum) + (Ovflow shl 3));
end;

function TMIXMAX.NextRaw: UInt64;
begin
  if FCounter <= MixmaxN - 1 then
  begin
    Result := FV[FCounter];
    Inc(FCounter);
  end
  else
  begin
    Iterate;
    FCounter := 2;
    Result := FV[1];
  end;
end;

function TMIXMAX.Next: UInt32;
begin
  Result := UInt32(NextRaw shr 29); // top 32 of 61 bits
end;

end.
