program test_prng_all;

{$I ../src/Holon.PRNG.inc}

// Runs every generator's fixture in one program, in the same order as
// samples/algos/sample_all.dpr, so the whole PRNG suite can be checked with a
// single build.

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.MiddleSquare in '../src/Holon.PRNG.MiddleSquare.pas',
  Holon.PRNG.Lehmer in '../src/Holon.PRNG.Lehmer.pas',
  Holon.PRNG.LCG in '../src/Holon.PRNG.LCG.pas',
  Holon.PRNG.LFG in '../src/Holon.PRNG.LFG.pas',
  Holon.PRNG.LFSR in '../src/Holon.PRNG.LFSR.pas',
  Holon.PRNG.BBS in '../src/Holon.PRNG.BBS.pas',
  Holon.PRNG.ACORN in '../src/Holon.PRNG.ACORN.pas',
  Holon.PRNG.MIXMAX in '../src/Holon.PRNG.MIXMAX.pas',
  Holon.PRNG.AWC in '../src/Holon.PRNG.AWC.pas',
  Holon.PRNG.SWB in '../src/Holon.PRNG.SWB.pas',
  Holon.PRNG.KISS in '../src/Holon.PRNG.KISS.pas',
  Holon.PRNG.MWC in '../src/Holon.PRNG.MWC.pas',
  Holon.PRNG.CMWC in '../src/Holon.PRNG.CMWC.pas',
  Holon.PRNG.MT19937 in '../src/Holon.PRNG.MT19937.pas',
  Holon.PRNG.Xorshift in '../src/Holon.PRNG.Xorshift.pas',
  Holon.PRNG.JSF in '../src/Holon.PRNG.JSF.pas',
  Holon.PRNG.SplitMix in '../src/Holon.PRNG.SplitMix.pas',
  Holon.PRNG.PCG in '../src/Holon.PRNG.PCG.pas',
  Holon.PRNG.RCB in '../src/Holon.PRNG.RCB.pas',
  Holon.PRNG.Mulberry32 in '../src/Holon.PRNG.Mulberry32.pas',
  Holon.PRNG.MSWS in '../src/Holon.PRNG.MSWS.pas',
  Holon.PRNG.XorshiftRPlus in '../src/Holon.PRNG.XorshiftRPlus.pas',
  Holon.PRNG.Xoroshiro128Plus in '../src/Holon.PRNG.Xoroshiro128Plus.pas',
  Holon.PRNG.Squares in '../src/Holon.PRNG.Squares.pas',
  Holon.PRNG.LXM in '../src/Holon.PRNG.LXM.pas',
  Holon.PRNG.CWG in '../src/Holon.PRNG.CWG.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeMiddleSquare(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMiddleSquare.Create(ASeed, Integer(AParam));
end;

function MakeTLehmer(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLehmer.Create(ASeed, AParam);
end;

function MakeTLinearCongruential(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLinearCongruential.Create(ASeed, AParam);
end;

function MakeTLaggedFibonacci(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLaggedFibonacci.Create(ASeed, AParam);
end;

function MakeTLFSR(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLFSR.Create(ASeed, AParam);
end;

function MakeBlumBlumShub(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TBlumBlumShub.Create(ASeed, AParam);
end;

function MakeTACORN(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TACORN.Create(ASeed, AParam);
end;

function MakeTMIXMAX(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMIXMAX.Create(ASeed, AParam);
end;

function MakeTAddWithCarry(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TAddWithCarry.Create(ASeed, AParam);
end;

function MakeTSubtractWithBorrow(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TSubtractWithBorrow.Create(ASeed, AParam);
end;

function MakeTKISS(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TKISS.Create(ASeed, AParam);
end;

function MakeTMultiplyWithCarry(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMultiplyWithCarry.Create(ASeed, AParam);
end;

function MakeTComplementaryMWC(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TComplementaryMWC.Create(ASeed, AParam);
end;

function MakeTMersenneTwister(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMersenneTwister.Create(ASeed, AParam);
end;

function MakeTXorshift(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TXorshift.Create(ASeed, AParam);
end;

function MakeTJSF(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TJSF.Create(ASeed, AParam);
end;

function MakeTSplitMix64(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TSplitMix64.Create(ASeed, AParam);
end;

function MakeTPCG32(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TPCG32.Create(ASeed, AParam);
end;

function MakeTRandomCycleBit(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TRandomCycleBit.Create(ASeed, AParam);
end;

function MakeTMulberry32(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMulberry32.Create(ASeed, AParam);
end;

function MakeTMiddleSquareWeyl(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMiddleSquareWeyl.Create(ASeed, AParam);
end;

function MakeTXorshiftRPlus(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TXorshiftRPlus.Create(ASeed, AParam);
end;

function MakeTXoroshiro128Plus(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TXoroshiro128Plus.Create(ASeed, AParam);
end;

function MakeTSquares(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TSquares.Create(ASeed, AParam);
end;

function MakeTLXM(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLXM.Create(ASeed, AParam);
end;

function MakeTCollatzWeyl(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TCollatzWeyl.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('middle_square', MakeMiddleSquare);
    RunFixture('lehmer', MakeTLehmer);
    RunFixture('lcg', MakeTLinearCongruential);
    RunFixture('lfg', MakeTLaggedFibonacci);
    RunFixture('lfsr', MakeTLFSR, SampleBit);
    RunFixture('bbs', MakeBlumBlumShub, SampleBit);
    RunFixture('acorn', MakeTACORN);
    RunFixture('mixmax', MakeTMIXMAX);
    RunFixture('awc', MakeTAddWithCarry);
    RunFixture('swb', MakeTSubtractWithBorrow);
    RunFixture('kiss', MakeTKISS);
    RunFixture('mwc', MakeTMultiplyWithCarry);
    RunFixture('cmwc', MakeTComplementaryMWC);
    RunFixture('mt19937', MakeTMersenneTwister);
    RunFixture('xorshift', MakeTXorshift);
    RunFixture('jsf', MakeTJSF);
    RunFixture('splitmix', MakeTSplitMix64);
    RunFixture('pcg32', MakeTPCG32);
    RunFixture('rcb', MakeTRandomCycleBit);
    RunFixture('mulberry32', MakeTMulberry32);
    RunFixture('msws', MakeTMiddleSquareWeyl);
    RunFixture('xorshiftr_plus', MakeTXorshiftRPlus);
    RunFixture('xoroshiro128plus', MakeTXoroshiro128Plus);
    RunFixture('squares', MakeTSquares);
    RunFixture('lxm', MakeTLXM);
    RunFixture('cwg', MakeTCollatzWeyl);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
