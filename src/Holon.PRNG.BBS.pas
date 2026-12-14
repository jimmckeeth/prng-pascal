unit Holon.PRNG.BBS;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

const
  // Above this the shift-add MulMod itself overflows: it forms Res + A and
  // A shl 1 on residues, both of which must stay inside a UInt64.
  MaxBlumModulus = UInt64($7FFFFFFFFFFFFFFF);

type
  { TBlumBlumShub }
  // Blum Blum Shub (BBS): x[n+1] := x[n]^2 mod M, emitting the parity of each
  // new state. M should be the product of two distinct primes congruent to
  // 3 mod 4, and the seed must be coprime to M -- SetSeed enforces the seed
  // requirement, the choice of M is left to the caller.
  TBlumBlumShub = class(TBitPRNG)
  private
    FState: UInt64;
    FM: UInt64;
    // True when M is too large for a single multiply to stay exact.
    FWideModulus: Boolean;
    function MulMod(A, B, M: UInt64): UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; P, Q: UInt32); overload;
    constructor Create(ASeed: UInt64; AM: UInt64); overload;
    function NextBit: Byte; override;
    property State: UInt64 read FState;
    property M: UInt64 read FM;
  end;

implementation

function Gcd(A, B: UInt64): UInt64;
var
  T: UInt64;
begin
  while B <> 0 do
  begin
    T := B;
    B := A mod B;
    A := T;
  end;
  Result := A;
end;

{ TBlumBlumShub }

function TBlumBlumShub.MulMod(A, B, M: UInt64): UInt64;
var
  Res: UInt64;
begin
  // When M fits in 32 bits the product of two residues is at most 64 bits, so
  // the single multiply is exact. That covers every modulus built by the
  // Create(Seed, P, Q) overload, and is roughly 64x cheaper than the fallback.
  if not FWideModulus then
  begin
    Result := ((A mod M) * (B mod M)) mod M;
    Exit;
  end;

  // Russian-peasant multiplication, adding and doubling under the modulus so
  // that no intermediate exceeds a UInt64.
  Res := 0;
  A := A mod M;
  while B > 0 do
  begin
    if (B and 1) = 1 then
      Res := (Res + A) mod M;
    A := (A shl 1) mod M;
    B := B shr 1;
  end;
  Result := Res;
end;

constructor TBlumBlumShub.Create(ASeed: UInt64; P, Q: UInt32);
begin
  Create(ASeed, UInt64(P) * UInt64(Q));
end;

constructor TBlumBlumShub.Create(ASeed: UInt64; AM: UInt64);
begin
  inherited Create;
  // M = 2 leaves no residue that is both >= 2 and coprime to M, so SetSeed
  // would have nothing to select.
  if AM < 3 then
    raise Exception.Create('M must be >= 3');
  if AM > MaxBlumModulus then
    raise Exception.CreateFmt('M must be <= %d, larger moduli overflow MulMod',
      [MaxBlumModulus]);
  FM := AM;
  FWideModulus := AM > High(UInt32);
  SetSeed(ASeed);
end;

procedure TBlumBlumShub.SetSeed(ASeed: UInt64);
begin
  FState := ASeed mod FM;
  // 0 and 1 are fixed points, and a seed sharing a factor with M collapses onto
  // a short cycle -- seed 7 with M = 7 * 19 alternates 7, 49 forever, emitting
  // nothing but 1 bits. Advance to the next usable residue rather than raising,
  // so that Randomize cannot fail on an unlucky draw. This terminates because
  // M - 1 is always coprime to M and is >= 2 for every M the constructor allows.
  while (FState < 2) or (Gcd(FState, FM) <> 1) do
    FState := (FState + 1) mod FM;
end;

function TBlumBlumShub.NextBit: Byte;
begin
  FState := MulMod(FState, FState, FM);
  {$IFDEF PRNG_TRACE}TraceValue('FState := MulMod(FState, FState, FM);', UInt64(FState));{$ENDIF}
  Result := FState and 1; // Parity is the least significant bit
  {$IFDEF PRNG_TRACE}TraceValue('Result := FState and 1;', UInt64(Result));{$ENDIF}
end;

end.
