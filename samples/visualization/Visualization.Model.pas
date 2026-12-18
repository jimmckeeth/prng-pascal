unit Visualization.Model;

{$I ../../src/Holon.PRNG.inc}

interface

uses SysUtils, Holon.PRNG;

const
  GeneratorCount = 26;
  GeneratorNames: array[0..GeneratorCount - 1] of string = (
    'middle_square',
    'lehmer',
    'lcg',
    'lfg',
    'lfsr',
    'bbs',
    'acorn',
    'mixmax',
    'awc',
    'swb',
    'kiss',
    'mwc',
    'cmwc',
    'mt19937',
    'xorshift',
    'jsf',
    'splitmix',
    'pcg32',
    'rcb',
    'mulberry32',
    'msws',
    'xorshiftr_plus',
    'xoroshiro128plus',
    'squares',
    'lxm',
    'cwg');

  GeneratorTitles: array[0..GeneratorCount - 1] of string = (
    '1946  Middle Square', '1951  Lehmer / Park-Miller', '1958  LCG',
    '1958  Lagged Fibonacci', '1965  LFSR', '1986  Blum Blum Shub',
    '1989  ACORN', '1991  MIXMAX', '1991  Add with Carry',
    '1991  Subtract with Borrow', '1993  KISS', '1994  Multiply with Carry',
    '1997  Complementary MWC', '1998  Mersenne Twister', '2003  Xorshift',
    '2007  JSF', '2014  SplitMix64', '2014  PCG32', '2016  Random Cycle Bit',
    '2017  Mulberry32', '2017  Middle Square Weyl', '2018  XorshiftR+',
    '2018  Xoroshiro128+', '2020  Squares', '2021  LXM', '2023  Collatz-Weyl');

  GeneratorDescriptions: array[0..GeneratorCount - 1] of string = (
    'Square the state and keep the middle decimal digits. Short cycles and collapse to zero are visible here.',
    'Multiply modulo 2^31 - 1. The two variants use the Park-Miller multipliers 16807 and 48271.',
    'Multiply, add, then reduce modulo m. Output shift and width model the selected library preset. Try RANDU in the lattice view.',
    'Add two words at fixed lags in a circular buffer, with unsigned 32-bit wraparound.',
    'A right-shifting Galois register. Each UInt32 packs 32 successive output bits, least significant bit first.',
    'Square modulo a product of Blum primes. Each UInt32 packs 32 successive parity bits, least significant bit first.',
    'Update a ladder of cumulative sums modulo 2^60, then return the high 32 bits of the final level.',
    'A 17-element matrix recurrence modulo 2^61 - 1. A batch of state updates produces the next block of outputs.',
    'Add two lagged words plus a carry; propagate overflow into the next iteration.',
    'Subtract lagged words and the incoming borrow; unsigned wraparound supplies the next output.',
    'Combine congruential, xorshift and multiply-with-carry components into one 32-bit output.',
    'Multiply a word and add the carry; split the wide result into the next word and carry.',
    'A 4096-word complementary multiply-with-carry generator. Refill behavior appears in the executed trace.',
    'Twist a 624-word state in batches, then temper each word with shifts and XORs.',
    'XOR the state with shifted copies. Choose xorshift32, xorshift64 or xorshift128 using the variant parameter.',
    'Jenkins Small Fast: subtraction, rotations and additions evolve four 32-bit state words.',
    'Advance a 64-bit Weyl sequence, then mix it with XOR shifts and multiplications. Next returns the high 32 bits.',
    'Advance a 64-bit LCG; permute its previous state with an XOR shift and a data-dependent rotation.',
    'A reduced-bit feedback generator. Three state-mutating passes run in the fixed order used by this repository.',
    'Advance a 32-bit state, then apply multiplicative mixing and XOR shifts.',
    'Square the state, add a Weyl sequence and rotate the 64-bit word by 32 bits.',
    'Reduced xorshift plus an additive output. Next returns the high 32 bits of the 64-bit generator.',
    'Add two 64-bit state words for output, then update them with XORs, shifts and rotations.',
    'A counter and an odd key feed four rounds of squaring and halfword rotations.',
    'Combine a 64-bit LCG and xoroshiro state, then mix their sum. Next returns the high 32 bits.',
    'A Collatz-inspired recurrence combined with a Weyl sequence, exposed through the repository implementation.');

function NewGenerator(Index: Integer; Seed, Param: UInt64): TCustomPRNG;
function DefaultParameter(Index: Integer): string;
function ParameterHelp(Index: Integer): string;
function OutputScale(Index: Integer; Param: UInt64): Double;
function GeneratorCode(Index: Integer): string;
function ParseUnsigned(const S, Caption: string): UInt64;

implementation

uses
  Holon.PRNG.MiddleSquare, Holon.PRNG.Lehmer, Holon.PRNG.LCG, Holon.PRNG.LFG,
  Holon.PRNG.LFSR, Holon.PRNG.BBS, Holon.PRNG.ACORN, Holon.PRNG.MIXMAX,
  Holon.PRNG.AWC, Holon.PRNG.SWB, Holon.PRNG.KISS, Holon.PRNG.MWC,
  Holon.PRNG.CMWC, Holon.PRNG.MT19937, Holon.PRNG.Xorshift, Holon.PRNG.JSF,
  Holon.PRNG.SplitMix, Holon.PRNG.PCG, Holon.PRNG.RCB, Holon.PRNG.Mulberry32,
  Holon.PRNG.MSWS, Holon.PRNG.XorshiftRPlus, Holon.PRNG.Xoroshiro128Plus,
  Holon.PRNG.Squares, Holon.PRNG.LXM, Holon.PRNG.CWG;

function ParseUnsigned(const S, Caption: string): UInt64;
var Text: string;
begin
  Text := Trim(S);
  if SameText(Copy(Text, 1, 2), '0x') then Text := '$' + Copy(Text, 3, MaxInt);
  if (Text = '') or (Copy(Text, 1, 1) = '-') or not TryStrToUInt64(Text, Result) then
    raise Exception.Create(Caption + ': enter an unsigned 64-bit decimal or $hex value.');
end;

function NewGenerator(Index: Integer; Seed, Param: UInt64): TCustomPRNG;
begin
  case Index of
    0: Result := TMiddleSquare.Create(Seed, Integer(Param));
    1: Result := TLehmer.Create(Seed, Param);
    2: Result := TLinearCongruential.Create(Seed, Param);
    3: Result := TLaggedFibonacci.Create(Seed, Param);
    4: Result := TLFSR.Create(Seed, Param);
    5: Result := TBlumBlumShub.Create(Seed, Param);
    6: Result := TACORN.Create(Seed, Param);
    7: Result := TMIXMAX.Create(Seed, Param);
    8: Result := TAddWithCarry.Create(Seed, Param);
    9: Result := TSubtractWithBorrow.Create(Seed, Param);
    10: Result := TKISS.Create(Seed, Param);
    11: Result := TMultiplyWithCarry.Create(Seed, Param);
    12: Result := TComplementaryMWC.Create(Seed, Param);
    13: Result := TMersenneTwister.Create(Seed, Param);
    14: Result := TXorshift.Create(Seed, Param);
    15: Result := TJSF.Create(Seed, Param);
    16: Result := TSplitMix64.Create(Seed, Param);
    17: Result := TPCG32.Create(Seed, Param);
    18: Result := TRandomCycleBit.Create(Seed, Param);
    19: Result := TMulberry32.Create(Seed, Param);
    20: Result := TMiddleSquareWeyl.Create(Seed, Param);
    21: Result := TXorshiftRPlus.Create(Seed, Param);
    22: Result := TXoroshiro128Plus.Create(Seed, Param);
    23: Result := TSquares.Create(Seed, Param);
    24: Result := TLXM.Create(Seed, Param);
    25: Result := TCollatzWeyl.Create(Seed, Param);
  else raise Exception.Create('Unknown generator');
  end;
end;

function DefaultParameter(Index: Integer): string;
begin
  case Index of
    0: Result := '8';
    2: Result := '1';
    4: Result := '$80200003';
    5: Result := '1000036000099';
    6: Result := '10';
    11: Result := '4294957665';
    16: Result := '$9E3779B97F4A7C15';
    17: Result := '54';
    20: Result := '$B5AD4ECEDA1CE2A9';
    23: Result := '$548C9DECBCE65297';
  else Result := '0';
  end;
end;

function ParameterHelp(Index: Integer): string;
begin
  case Index of
    0: Result := 'Decimal digits: 2, 4, 6 or 8';
    1: Result := 'Variant: 0 = 16807, 1 = 48271';
    2: Result := 'LCG preset (or custom settings below)';
    3: Result := 'Lags: 0 = (55,24), 1 = (17,5)';
    4: Result := 'Galois polynomial (32 bits, nonzero)';
    5: Result := 'BBS modulus (product of Blum primes)';
    6: Result := 'ACORN order: 1..64';
    11: Result := 'MWC multiplier';
    14: Result := 'Variant: 0 = 32, 1 = 64, 2 = 128 bits';
    16: Result := 'SplitMix gamma (odd)';
    17: Result := 'PCG stream selector';
    18: Result := 'RCB reseed: 0 = off, 1 = on';
    20, 23: Result := 'Weyl / Squares key (odd)';
  else Result := 'Reserved parameter (use 0)';
  end;
end;

function OutputScale(Index: Integer; Param: UInt64): Double;
var P: TLCGParams;
begin
  Result := 4294967296.0;
  case Index of
    0: begin
      Result := 1;
      while Param > 0 do begin Result := Result * 10; Dec(Param); end;
    end;
    1: Result := 2147483647.0;
    2: begin
      P := LCGPresets[Param];
      if P.OutBits < 32 then Result := UInt64(1) shl P.OutBits;
      if (P.Modulus > 0) and (P.Shift = 0) and (P.Modulus < Result) then
        Result := P.Modulus;
    end;
  end;
end;

function GeneratorCode(Index: Integer): string;
begin
  case Index of
{$I Visualization.Code.inc}
  else Result := '';
  end;
end;

end.
