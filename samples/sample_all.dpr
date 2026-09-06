program sample_all;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

// Runs every generator in the library side by side from the same seed, so the
// output of each can be eyeballed against the others.

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.middle_square in '../src/prng.middle_square.pas',
  prng.bbs in '../src/prng.bbs.pas',
  prng.lehmer in '../src/prng.lehmer.pas',
  prng.lcg in '../src/prng.lcg.pas',
  prng.lfg in '../src/prng.lfg.pas',
  prng.lfsr in '../src/prng.lfsr.pas',
  prng.acorn in '../src/prng.acorn.pas',
  prng.mixmax in '../src/prng.mixmax.pas',
  prng.awc in '../src/prng.awc.pas',
  prng.swb in '../src/prng.swb.pas',
  prng.kiss in '../src/prng.kiss.pas',
  prng.mwc in '../src/prng.mwc.pas',
  prng.mt19937 in '../src/prng.mt19937.pas',
  prng.cmwc in '../src/prng.cmwc.pas',
  prng.xorshift in '../src/prng.xorshift.pas',
  prng.jsf in '../src/prng.jsf.pas',
  prng.mulberry32 in '../src/prng.mulberry32.pas',
  prng.xorshiftr_plus in '../src/prng.xorshiftr_plus.pas',
  prng.xoroshiro128plus in '../src/prng.xoroshiro128plus.pas',
  prng.squares in '../src/prng.squares.pas';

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
  Show(1997, 'CMWC',              TComplementaryMWC.Create(Seed));
  Show(1998, 'Mersenne Twister',  TMersenneTwister.Create(Seed));
  Show(2003, 'Xorshift',          TXorshift.Create(Seed));
  Show(2007, 'JSF',               TJSF.Create(Seed));
  Show(2017, 'Mulberry32',        TMulberry32.Create(Seed));
  Show(2018, 'xorshiftr+',        TXorshiftRPlus.Create(Seed));
  Show(2018, 'Xoroshiro128+',     TXoroshiro128Plus.Create(Seed));
  Show(2020, 'Squares',           TSquares.Create(Seed));

  Writeln(StringOfChar('-', 88));
  Writeln;
  Writeln('Middle-square and Lehmer span less than 32 bits by construction');
  Writeln('(10^digits and 2^31-1), so their values look small next to the rest.');
  Writeln;

  // The global functions run on whichever generator the application installs.
  Writeln('Global RandomNumber, backed by Xoroshiro128+:');
  SetDefaultPRNG(TXoroshiro128Plus.Create(Seed));
  Write('  ');
  for i := 1 to 5 do
    Write(Format('%11u ', [RandomNumber]));
  Writeln;
end.
