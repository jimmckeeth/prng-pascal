program test_prng_optimizations;

{$I ../src/Holon.PRNG.inc}

// Compatibility tests for the optimized hot paths. Reference transitions use
// the pre-optimization arithmetic; the independent CSV fixtures remain the
// tests of agreement with the published algorithms.
uses
  SysUtils, Holon.PRNG, Holon.PRNG.LFSR, Holon.PRNG.BBS,
  Holon.PRNG.MT19937;

procedure Equal(const Context: string; Actual, Expected: UInt64);
begin
  if Actual <> Expected then
    raise Exception.CreateFmt('%s: got %s, expected %s',
      [Context, UIntToStr(Actual), UIntToStr(Expected)]);
end;

procedure CheckLFSR(Seed: UInt64; Poly: UInt32);
var
  P: TLFSR;
  State, Expected: UInt32;
  i, j: Integer;
  Bit: Byte;
begin
  P := TLFSR.Create(Seed, Poly);
  try
    State := UInt32(Seed);
    if State = 0 then State := 1;
    for i := 1 to 2000 do
    begin
      Expected := 0;
      for j := 0 to 31 do
      begin
        Bit := State and 1;
        State := State shr 1;
        if Bit <> 0 then State := State xor Poly;
        Expected := Expected or (UInt32(Bit) shl j);
      end;
      Equal('LFSR packed output', P.Next, Expected);
      Equal('LFSR packed state', P.State, State);
      // Interleave APIs to catch stale state after the local-state fast path.
      Bit := State and 1;
      State := State shr 1;
      if Bit <> 0 then State := State xor Poly;
      Equal('LFSR interleaved bit', P.NextBit, Bit);
      Equal('LFSR bit state', P.State, State);
    end;
  finally P.Free; end;
end;

function ReferenceMulMod(A, B, M: UInt64): UInt64;
begin
  // Original division-based reduction. M <= 2^63-1 keeps sums exact.
  Result := 0;
  A := A mod M;
  while B <> 0 do
  begin
    if (B and 1) <> 0 then Result := (Result + A) mod M;
    A := (A shl 1) mod M;
    B := B shr 1;
  end;
end;

procedure CheckBBS(Seed, M: UInt64);
var
  P: TBlumBlumShub;
  State: UInt64;
  Expected: UInt32;
  i, j: Integer;
begin
  P := TBlumBlumShub.Create(Seed, M);
  try
    // Seeding did not change in this optimization; fixtures cover normalization.
    State := P.State;
    for i := 1 to 1000 do
    begin
      Expected := 0;
      for j := 0 to 31 do
      begin
        State := ReferenceMulMod(State, State, M);
        Expected := Expected or (UInt32(State and 1) shl j);
      end;
      Equal('BBS packed output', P.Next, Expected);
      Equal('BBS packed state', P.State, State);
      State := ReferenceMulMod(State, State, M);
      Equal('BBS interleaved bit', P.NextBit, State and 1);
      Equal('BBS bit state', P.State, State);
    end;
  finally P.Free; end;
end;

procedure CheckMT(Seed: UInt64);
var
  P: TMersenneTwister;
  State: array[0..623] of UInt32;
  Index, i, Draw: Integer;
  Y: UInt32;
begin
  P := TMersenneTwister.Create(Seed);
  try
    State[0] := UInt32(Seed);
    for i := 1 to 623 do
      State[i] := UInt32(1812433253) *
        (State[i - 1] xor (State[i - 1] shr 30)) + UInt32(i);
    Index := 624;
    for Draw := 1 to 10000 do
    begin
      if Index = 624 then
      begin
        // Original single loop, deliberately retaining modulo and branches.
        for i := 0 to 623 do
        begin
          Y := (State[i] and $80000000) or
            (State[(i + 1) mod 624] and $7FFFFFFF);
          State[i] := State[(i + 397) mod 624] xor (Y shr 1);
          if (Y and 1) <> 0 then State[i] := State[i] xor $9908B0DF;
        end;
        Index := 0;
      end;
      Y := State[Index];
      Inc(Index);
      Y := Y xor (Y shr 11);
      Y := Y xor ((Y shl 7) and $9D2C5680);
      Y := Y xor ((Y shl 15) and $EFC60000);
      Y := Y xor (Y shr 18);
      Equal('MT19937 draw ' + IntToStr(Draw), P.Next, Y);
    end;
  finally P.Free; end;
end;

const
  Seeds: array[0..4] of UInt64 = (0, 1, 12345, $FFFFFFFF, $FFFFFFFFFFFFFFFF);
  Moduli: array[0..4] of UInt64 = (133, $FFFFFFFF, $100000001,
    $7FFFFFFFFFFFFFE7, $7FFFFFFFFFFFFFFF);
var
  i, j: Integer;
begin
  try
    for i := Low(Seeds) to High(Seeds) do
    begin
      CheckLFSR(Seeds[i], DefaultLFSRPolynomial);
      CheckLFSR(Seeds[i], $80000057);
      CheckMT(Seeds[i]);
      for j := Low(Moduli) to High(Moduli) do CheckBBS(Seeds[i], Moduli[j]);
    end;
    Writeln('Optimization regressions passed: packed/interleaved LFSR and BBS,');
    Writeln('32/64-bit BBS modulus boundaries, and 50,000 MT19937 draws.');
  except
    on E: Exception do
    begin
      Writeln(E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
