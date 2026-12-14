unit Holon.PRNG.LXM;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TLXM }
  // LXM (Steele and Vigna, 2021), the L64X128Mix member of the family and the
  // backbone of java.util.random in Java 17. Three parts, as the name says:
  //
  //   L  a 64-bit LCG, which has a short but perfectly regular period
  //   X  a xoroshiro128 xor-based generator, whose period is coprime to it
  //   M  a mixing function, Lea's 64-bit finaliser, over the sum of the two
  //
  // Neither subgenerator is good enough alone -- the LCG's low bits are weak
  // and the xor generator is linear -- but their periods are coprime, so the
  // combined period is 2^64 * (2^128 - 1), and the mixer hides the structure of
  // both. Each instance also has its own odd additive parameter a, which is
  // what makes the family cheaply splittable into independent streams.
  //
  // Seeding follows Java's own single-argument constructor, so this reproduces
  // L64X128MixRandom's output exactly for a given seed.
  TLXM = class(TCustomPRNG)
  private
    FA, FS, FX0, FX1: UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    function Next64: UInt64;
  end;

implementation

const
  LxmM = UInt64($D1342543DE82EF95);   // the LCG multiplier
  GoldenRatio64 = UInt64($9E3779B97F4A7C15);
  SilverRatio64 = UInt64($6A09E667F3BCC909);

function MixStafford13(Z: UInt64): UInt64; inline;
begin
  Z := (Z xor (Z shr 30)) * UInt64($BF58476D1CE4E5B9);
  Z := (Z xor (Z shr 27)) * UInt64($94D049BB133111EB);
  Result := Z xor (Z shr 31);
end;

function MixMurmur64(Z: UInt64): UInt64; inline;
begin
  Z := (Z xor (Z shr 33)) * UInt64($FF51AFD7ED558CCD);
  Z := (Z xor (Z shr 33)) * UInt64($C4CEB9FE1A85EC53);
  Result := Z xor (Z shr 33);
end;

function MixLea64(Z: UInt64): UInt64; inline;
begin
  Z := (Z xor (Z shr 32)) * UInt64($DABA0B6EB09322E3);
  Z := (Z xor (Z shr 32)) * UInt64($DABA0B6EB09322E3);
  Result := Z xor (Z shr 32);
end;

constructor TLXM.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetSeed(ASeed);
end;

procedure TLXM.SetSeed(ASeed: UInt64);
var
  S, V: UInt64;
begin
  S := ASeed xor SilverRatio64;
  FA := MixMurmur64(S) or 1; // the additive parameter must be odd
  FS := 1;
  FX0 := MixStafford13(S);
  FX1 := MixStafford13(S + GoldenRatio64);
  // An all-zero xoroshiro state is a fixed point.
  if (FX0 or FX1) = 0 then
  begin
    V := FS;
    FX0 := MixStafford13(V + GoldenRatio64);
    FX1 := MixStafford13(V + GoldenRatio64 + GoldenRatio64);
  end;
end;

function TLXM.Next64: UInt64;
var
  Q0, Q1: UInt64;
begin
  // The result comes from the state as it stands, before either subgenerator
  // advances, which is what lets the two updates overlap with it.
  Result := MixLea64(FS + FX0);
  {$IFDEF PRNG_TRACE}TraceValue('Result := MixLea64(FS + FX0);', UInt64(Result));{$ENDIF}

  FS := LxmM * FS + FA;
  {$IFDEF PRNG_TRACE}TraceValue('FS := LxmM * FS + FA;', UInt64(FS));{$ENDIF}

  Q0 := FX0;
  {$IFDEF PRNG_TRACE}TraceValue('Q0 := FX0;', UInt64(Q0));{$ENDIF}
  Q1 := FX1;
  {$IFDEF PRNG_TRACE}TraceValue('Q1 := FX1;', UInt64(Q1));{$ENDIF}
  Q1 := Q1 xor Q0;
  {$IFDEF PRNG_TRACE}TraceValue('Q1 := Q1 xor Q0;', UInt64(Q1));{$ENDIF}
  Q0 := RotL64(Q0, 24) xor Q1 xor (Q1 shl 16);
  {$IFDEF PRNG_TRACE}TraceValue('Q0 := RotL64(Q0, 24) xor Q1 xor (Q1 shl 16);', UInt64(Q0));{$ENDIF}
  Q1 := RotL64(Q1, 37);
  {$IFDEF PRNG_TRACE}TraceValue('Q1 := RotL64(Q1, 37);', UInt64(Q1));{$ENDIF}
  FX0 := Q0;
  {$IFDEF PRNG_TRACE}TraceValue('FX0 := Q0;', UInt64(FX0));{$ENDIF}
  FX1 := Q1;
  {$IFDEF PRNG_TRACE}TraceValue('FX1 := Q1;', UInt64(FX1));{$ENDIF}
end;

function TLXM.Next: UInt32;
begin
  Result := UInt32(Next64 shr 32);
  {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32(Next64 shr 32);', UInt64(Result));{$ENDIF}
end;

end.
