program sample_all;

{$I ../../src/Holon.PRNG.inc}

// Runs every generator in the library side by side from the same seed, so the
// output of each can be eyeballed against the others.

uses
  SysUtils,
  Holon.PRNG in '../../src/Holon.PRNG.pas',
  Holon.PRNG.MiddleSquare in '../../src/Holon.PRNG.MiddleSquare.pas',
  Holon.PRNG.BBS in '../../src/Holon.PRNG.BBS.pas',
  Holon.PRNG.Lehmer in '../../src/Holon.PRNG.Lehmer.pas',
  Holon.PRNG.LCG in '../../src/Holon.PRNG.LCG.pas',
  Holon.PRNG.LFG in '../../src/Holon.PRNG.LFG.pas',
  Holon.PRNG.LFSR in '../../src/Holon.PRNG.LFSR.pas',
  Holon.PRNG.ACORN in '../../src/Holon.PRNG.ACORN.pas',
  Holon.PRNG.MIXMAX in '../../src/Holon.PRNG.MIXMAX.pas',
  Holon.PRNG.AWC in '../../src/Holon.PRNG.AWC.pas',
  Holon.PRNG.SWB in '../../src/Holon.PRNG.SWB.pas',
  Holon.PRNG.KISS in '../../src/Holon.PRNG.KISS.pas',
  Holon.PRNG.MWC in '../../src/Holon.PRNG.MWC.pas',
  Holon.PRNG.MT19937 in '../../src/Holon.PRNG.MT19937.pas',
  Holon.PRNG.CMWC in '../../src/Holon.PRNG.CMWC.pas',
  Holon.PRNG.Xorshift in '../../src/Holon.PRNG.Xorshift.pas',
  Holon.PRNG.JSF in '../../src/Holon.PRNG.JSF.pas',
  Holon.PRNG.Mulberry32 in '../../src/Holon.PRNG.Mulberry32.pas',
  Holon.PRNG.XorshiftRPlus in '../../src/Holon.PRNG.XorshiftRPlus.pas',
  Holon.PRNG.Xoroshiro128Plus in '../../src/Holon.PRNG.Xoroshiro128Plus.pas',
  Holon.PRNG.Squares in '../../src/Holon.PRNG.Squares.pas',
  Holon.PRNG.SplitMix in '../../src/Holon.PRNG.SplitMix.pas',
  Holon.PRNG.PCG in '../../src/Holon.PRNG.PCG.pas',
  Holon.PRNG.MSWS in '../../src/Holon.PRNG.MSWS.pas',
  Holon.PRNG.RCB in '../../src/Holon.PRNG.RCB.pas',
  Holon.PRNG.LXM in '../../src/Holon.PRNG.LXM.pas',
  Holon.PRNG.CWG in '../../src/Holon.PRNG.CWG.pas',
  Holon.CSPRNG.Core in '../../src/Holon.CSPRNG.Core.pas',
  Holon.CSPRNG.ISAAC in '../../src/Holon.CSPRNG.ISAAC.pas',
  Holon.PRNG.Interfaces in '../../src/Holon.PRNG.Interfaces.pas',
  Holon.PRNG.Provider in '../../src/Holon.PRNG.Provider.pas';

const
  Seed = 12345;

// Takes ownership of APRNG and prints its first few outputs.
procedure Show(AYear: Integer; const AName: string; APRNG: TCustomPRNG);
var
  i: Integer;
  Line: string;
begin
  try
    Line := '';
    for i := 1 to 5 do
      Line := Line + Format('%11u ', [APRNG.Next]);
    Writeln(Format('%4d  %-22s %s', [AYear, AName, Line]));
  finally
    APRNG.Free;
  end;
end;

// The cryptographic generators are a sibling hierarchy, not TCustomPRNG
// descendants, so they get their own Show.
procedure ShowC(AYear: Integer; const AName: string; ACSPRNG: TCustomCSPRNG);
var
  i: Integer;
  Line: string;
begin
  try
    Line := '';
    for i := 1 to 5 do
      Line := Line + Format('%11u ', [ACSPRNG.Next]);
    Writeln(Format('%4d  %-22s %s', [AYear, AName, Line]));
  finally
    ACSPRNG.Free;
  end;
end;

var
  i: Integer;
begin
  Writeln('Every generator, seeded with ', Seed);
  Writeln(StringOfChar('-', 88));
  Writeln(Format('%4s  %-22s %s', ['Year', 'Generator', 'First five outputs']));
  Writeln(StringOfChar('-', 88));

  Show(1946, 'Middle-square',     TMiddleSquare.Create(Seed, 8));
  Show(1951, 'Lehmer',            TLehmer.Create(Seed));
  Show(1958, 'LCG',               TLinearCongruential.Create(Seed));
  Show(1958, 'Lagged Fibonacci',  TLaggedFibonacci.Create(Seed));
  Show(1965, 'LFSR',              TLFSR.Create(Seed));
  Show(1986, 'Blum Blum Shub',    TBlumBlumShub.Create(Seed, UInt64(3000000019) * UInt64(3000000007)));
  Show(1989, 'ACORN',             TACORN.Create(Seed));
  Show(1991, 'MIXMAX',            TMIXMAX.Create(Seed));
  Show(1991, 'Add-with-carry',    TAddWithCarry.Create(Seed));
  Show(1991, 'Subtract-w-borrow', TSubtractWithBorrow.Create(Seed));
  Show(1993, 'KISS',              TKISS.Create(Seed));
  Show(1994, 'Multiply-w-carry',  TMultiplyWithCarry.Create(Seed));
  ShowC(1996, 'ISAAC',            TISAAC.Create(UInt64(Seed)));
  ShowC(1996, 'ISAAC-64',         TISAAC64.Create(UInt64(Seed)));
  Show(1997, 'CMWC',              TComplementaryMWC.Create(Seed));
  Show(1998, 'Mersenne Twister',  TMersenneTwister.Create(Seed));
  Show(2003, 'Xorshift',          TXorshift.Create(Seed));
  Show(2007, 'JSF',               TJSF.Create(Seed));
  Show(2014, 'SplitMix',          TSplitMix64.Create(Seed));
  Show(2014, 'PCG32',             TPCG32.Create(Seed));
  Show(2016, 'RCB',               TRandomCycleBit.Create(Seed));
  Show(2017, 'Mulberry32',        TMulberry32.Create(Seed));
  Show(2017, 'Middle-Sq Weyl',    TMiddleSquareWeyl.Create(Seed));
  Show(2018, 'xorshiftr+',        TXorshiftRPlus.Create(Seed));
  Show(2018, 'Xoroshiro128+',     TXoroshiro128Plus.Create(Seed));
  Show(2020, 'Squares',           TSquares.Create(Seed));
  Show(2021, 'LXM',               TLXM.Create(Seed));
  Show(2023, 'Collatz-Weyl',      TCollatzWeyl.Create(Seed));

  Writeln(StringOfChar('-', 88));
  Writeln;
  Writeln('Middle-square and Lehmer span less than 32 bits by construction');
  Writeln('(10^digits and 2^31-1), so their values look small next to the rest.');
  Writeln('The LCG line is one of 22 presets -- see Holon.PRNG.LCG for the rest.');
  Writeln;

  // The global functions run on whichever generator the application installs.
  Writeln('Global RandomNumber, backed by Xoroshiro128+:');
  SetDefaultPRNG(TXoroshiro128Plus.Create(Seed));
  Write('  ');
  for i := 1 to 5 do
    Write(Format('%11u ', [RandomNumber]));
  Writeln;
  Writeln;

  // Holon.PRNG.Provider builds a generator by name instead of by unit/class,
  // handing back IPRNG -- no .Free anywhere, lifetime is refcount-managed.
  Writeln('Via the provider, by name (''xoroshiro128plus''):');
  SetDefaultPRNG(CreatePRNG('xoroshiro128plus', Seed, 0));
  Write('  ');
  for i := 1 to 5 do
    Write(Format('%11u ', [RandomNumber]));
  Writeln;
end.
