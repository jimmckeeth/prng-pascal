unit Holon.CSPRNG.ISAAC;

{$I Holon.PRNG.inc}

interface

uses
  Holon.PRNG, Holon.CSPRNG.Core;

const
  IsaacSize = 256;

type
  TISAACSeed = array[0..IsaacSize - 1] of UInt32;
  TISAAC64Seed = array[0..IsaacSize - 1] of UInt64;

  { TISAAC }
  // Bob Jenkins' ISAAC (Indirection, Shift, Accumulate, Add, Count), the 32-bit
  // version from his public domain rand.c. State is a 256-word table mm plus the
  // accumulator a, the previous result b and a counter c; one pass rewrites all
  // of mm and fills a 256-word result block.
  //
  // Like the reference's rand() macro, results are handed out from the top of
  // each block downwards (index 255 first).
  TISAAC = class(TCustomCSPRNG)
  private
    FRsl: array[0..IsaacSize - 1] of UInt32;
    FMem: array[0..IsaacSize - 1] of UInt32;
    FA, FB, FC: UInt32;
    FCount: Integer;
    procedure Step(AMix: UInt32; var M, M2, R: Integer);
    procedure Generate;
    procedure Init(const ASeed: TISAACSeed);
  public
    // The reference's randinit(TRUE): all 256 words are the seed.
    constructor Create(const ASeed: TISAACSeed); overload;
    // Convenience: expands one value through SplitMix64 into the 256 words. This
    // is NOT part of ISAAC and matches no published vector.
    constructor Create(ASeed: UInt64); overload;
    function Next: UInt32; override;
  end;

  { TISAAC64 }
  // ISAAC-64, from Jenkins' isaac64.c: the same structure on 64-bit words, with
  // shift constants retuned for 64 bits and a complement in the first step of
  // each group of four to mix an all-zero state. Next64 is the native output and
  // Next returns its high 32 bits.
  TISAAC64 = class(TCustomCSPRNG)
  private
    FRsl: array[0..IsaacSize - 1] of UInt64;
    FMem: array[0..IsaacSize - 1] of UInt64;
    FA, FB, FC: UInt64;
    FCount: Integer;
    procedure Step(AMix: UInt64; var M, M2, R: Integer);
    procedure Generate;
    procedure Init(const ASeed: TISAAC64Seed);
  public
    constructor Create(const ASeed: TISAAC64Seed); overload;
    constructor Create(ASeed: UInt64); overload;
    function Next: UInt32; override;
    function Next64: UInt64;
  end;

implementation

const
  Golden32 = UInt32($9E3779B9);
  Golden64 = UInt64($9E3779B97F4A7C13);

{ TISAAC }

procedure Mix32(var A, B, C, D, E, F, G, H: UInt32);
begin
  A := A xor (B shl 11); D := D + A; B := B + C;
  B := B xor (C shr 2);  E := E + B; C := C + D;
  C := C xor (D shl 8);  F := F + C; D := D + E;
  D := D xor (E shr 16); G := G + D; E := E + F;
  E := E xor (F shl 10); H := H + E; F := F + G;
  F := F xor (G shr 4);  A := A + F; G := G + H;
  G := G xor (H shl 8);  B := B + G; H := H + A;
  H := H xor (A shr 9);  C := C + H; A := A + B;
end;

constructor TISAAC.Create(const ASeed: TISAACSeed);
begin
  inherited Create;
  Init(ASeed);
end;

constructor TISAAC.Create(ASeed: UInt64);
var
  LSeed: TISAACSeed;
  LState: UInt64;
  i: Integer;
begin
  LState := ASeed;
  for i := 0 to IsaacSize - 1 do
    LSeed[i] := UInt32(SplitMix64(LState) shr 32);
  Create(LSeed);
end;

// One rngstep of the reference. The ind() macro indexes mm by a byte offset
// masked to a word boundary, which is a word index of (x shr 2) and 255. The
// second lookup is ind(y shr 8), so its shift is 8 + 2.
procedure TISAAC.Step(AMix: UInt32; var M, M2, R: Integer);
var
  X, Y: UInt32;
begin
  X := FMem[M];
  FA := (FA xor AMix) + FMem[M2];
  Inc(M2);
  Y := FMem[(X shr 2) and (IsaacSize - 1)] + FA + FB;
  FMem[M] := Y;
  Inc(M);
  FB := FMem[(Y shr 10) and (IsaacSize - 1)] + X;
  FRsl[R] := FB;
  Inc(R);
end;

procedure TISAAC.Generate;
const
  Half = IsaacSize div 2;
var
  M, M2, R: Integer;
begin
  Inc(FC);
  FB := FB + FC;
  M := 0;
  M2 := Half;
  R := 0;
  while M < Half do
  begin
    Step(FA shl 13, M, M2, R);
    Step(FA shr 6, M, M2, R);
    Step(FA shl 2, M, M2, R);
    Step(FA shr 16, M, M2, R);
  end;
  M2 := 0;
  while M < IsaacSize do
  begin
    Step(FA shl 13, M, M2, R);
    Step(FA shr 6, M, M2, R);
    Step(FA shl 2, M, M2, R);
    Step(FA shr 16, M, M2, R);
  end;
end;

procedure TISAAC.Init(const ASeed: TISAACSeed);
var
  i: Integer;
  A, B, C, D, E, F, G, H: UInt32;
begin
  FA := 0;
  FB := 0;
  FC := 0;
  A := Golden32; B := Golden32; C := Golden32; D := Golden32;
  E := Golden32; F := Golden32; G := Golden32; H := Golden32;
  for i := 0 to 3 do
    Mix32(A, B, C, D, E, F, G, H);

  // First pass folds the seed in, second pass makes all of it affect all of mm.
  i := 0;
  while i < IsaacSize do
  begin
    A := A + ASeed[i];     B := B + ASeed[i + 1];
    C := C + ASeed[i + 2]; D := D + ASeed[i + 3];
    E := E + ASeed[i + 4]; F := F + ASeed[i + 5];
    G := G + ASeed[i + 6]; H := H + ASeed[i + 7];
    Mix32(A, B, C, D, E, F, G, H);
    FMem[i] := A;     FMem[i + 1] := B; FMem[i + 2] := C; FMem[i + 3] := D;
    FMem[i + 4] := E; FMem[i + 5] := F; FMem[i + 6] := G; FMem[i + 7] := H;
    Inc(i, 8);
  end;
  i := 0;
  while i < IsaacSize do
  begin
    A := A + FMem[i];     B := B + FMem[i + 1];
    C := C + FMem[i + 2]; D := D + FMem[i + 3];
    E := E + FMem[i + 4]; F := F + FMem[i + 5];
    G := G + FMem[i + 6]; H := H + FMem[i + 7];
    Mix32(A, B, C, D, E, F, G, H);
    FMem[i] := A;     FMem[i + 1] := B; FMem[i + 2] := C; FMem[i + 3] := D;
    FMem[i + 4] := E; FMem[i + 5] := F; FMem[i + 6] := G; FMem[i + 7] := H;
    Inc(i, 8);
  end;

  Generate;
  FCount := IsaacSize;
end;

function TISAAC.Next: UInt32;
begin
  if FCount = 0 then
  begin
    Generate;
    FCount := IsaacSize;
  end;
  Dec(FCount);
  Result := FRsl[FCount];
end;

{ TISAAC64 }

procedure Mix64(var A, B, C, D, E, F, G, H: UInt64);
begin
  A := A - E; F := F xor (H shr 9);  H := H + A;
  B := B - F; G := G xor (A shl 9);  A := A + B;
  C := C - G; H := H xor (B shr 23); B := B + C;
  D := D - H; A := A xor (C shl 15); C := C + D;
  E := E - A; B := B xor (D shr 14); D := D + E;
  F := F - B; C := C xor (E shl 20); E := E + F;
  G := G - C; D := D xor (F shr 17); F := F + G;
  H := H - D; E := E xor (G shl 14); G := G + H;
end;

constructor TISAAC64.Create(const ASeed: TISAAC64Seed);
begin
  inherited Create;
  Init(ASeed);
end;

constructor TISAAC64.Create(ASeed: UInt64);
var
  LSeed: TISAAC64Seed;
  LState: UInt64;
  i: Integer;
begin
  LState := ASeed;
  for i := 0 to IsaacSize - 1 do
    LSeed[i] := SplitMix64(LState);
  Create(LSeed);
end;

// Unlike the 32-bit step, the accumulator is replaced rather than xored into,
// and the index mask is 8-byte words: (x shr 3) and 255, so the second lookup,
// ind(y shr 8), shifts by 8 + 3.
procedure TISAAC64.Step(AMix: UInt64; var M, M2, R: Integer);
var
  X, Y: UInt64;
begin
  X := FMem[M];
  FA := AMix + FMem[M2];
  Inc(M2);
  Y := FMem[(X shr 3) and (IsaacSize - 1)] + FA + FB;
  FMem[M] := Y;
  Inc(M);
  FB := FMem[(Y shr 11) and (IsaacSize - 1)] + X;
  FRsl[R] := FB;
  Inc(R);
end;

procedure TISAAC64.Generate;
const
  Half = IsaacSize div 2;
var
  M, M2, R: Integer;
begin
  Inc(FC);
  FB := FB + FC;
  M := 0;
  M2 := Half;
  R := 0;
  while M < Half do
  begin
    Step(not (FA xor (FA shl 21)), M, M2, R);
    Step(FA xor (FA shr 5), M, M2, R);
    Step(FA xor (FA shl 12), M, M2, R);
    Step(FA xor (FA shr 33), M, M2, R);
  end;
  M2 := 0;
  while M < IsaacSize do
  begin
    Step(not (FA xor (FA shl 21)), M, M2, R);
    Step(FA xor (FA shr 5), M, M2, R);
    Step(FA xor (FA shl 12), M, M2, R);
    Step(FA xor (FA shr 33), M, M2, R);
  end;
end;

procedure TISAAC64.Init(const ASeed: TISAAC64Seed);
var
  i: Integer;
  A, B, C, D, E, F, G, H: UInt64;
begin
  FA := 0;
  FB := 0;
  FC := 0;
  A := Golden64; B := Golden64; C := Golden64; D := Golden64;
  E := Golden64; F := Golden64; G := Golden64; H := Golden64;
  for i := 0 to 3 do
    Mix64(A, B, C, D, E, F, G, H);

  i := 0;
  while i < IsaacSize do
  begin
    A := A + ASeed[i];     B := B + ASeed[i + 1];
    C := C + ASeed[i + 2]; D := D + ASeed[i + 3];
    E := E + ASeed[i + 4]; F := F + ASeed[i + 5];
    G := G + ASeed[i + 6]; H := H + ASeed[i + 7];
    Mix64(A, B, C, D, E, F, G, H);
    FMem[i] := A;     FMem[i + 1] := B; FMem[i + 2] := C; FMem[i + 3] := D;
    FMem[i + 4] := E; FMem[i + 5] := F; FMem[i + 6] := G; FMem[i + 7] := H;
    Inc(i, 8);
  end;
  i := 0;
  while i < IsaacSize do
  begin
    A := A + FMem[i];     B := B + FMem[i + 1];
    C := C + FMem[i + 2]; D := D + FMem[i + 3];
    E := E + FMem[i + 4]; F := F + FMem[i + 5];
    G := G + FMem[i + 6]; H := H + FMem[i + 7];
    Mix64(A, B, C, D, E, F, G, H);
    FMem[i] := A;     FMem[i + 1] := B; FMem[i + 2] := C; FMem[i + 3] := D;
    FMem[i + 4] := E; FMem[i + 5] := F; FMem[i + 6] := G; FMem[i + 7] := H;
    Inc(i, 8);
  end;

  Generate;
  FCount := IsaacSize;
end;

function TISAAC64.Next64: UInt64;
begin
  if FCount = 0 then
  begin
    Generate;
    FCount := IsaacSize;
  end;
  Dec(FCount);
  Result := FRsl[FCount];
end;

function TISAAC64.Next: UInt32;
begin
  Result := UInt32(Next64 shr 32);
end;

end.
