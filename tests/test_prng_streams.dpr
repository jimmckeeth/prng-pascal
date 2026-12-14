program test_prng_streams;

{$I ../src/Holon.PRNG.inc}
{$APPTYPE CONSOLE}

// Pins long output streams of every generator, so a hot-path optimization that
// changes even one value far into a stream is caught. The CSV fixtures hold a
// handful of values from independent implementations and prove agreement with
// each algorithm; this proves the output has not moved since.
//
// Each tests/data/stream_digests.csv row is an FNV-1a style fold of a stream:
// Next, then a reseed in mid-life (SetSeed must reset every field), then Next64
// or NextBit where the class has one, interleaved with Next. The digests were
// produced by building this program against the sources at commit 0d3a292, the
// last one before the hot paths were optimized:
//
//   git archive 0d3a292 src | tar -x -C <dir>
//   fpc -Fu<dir>/src ... tests/test_prng_streams.dpr
//   test_prng_streams --print > tests/data/stream_digests.csv
//
// Do not regenerate them from the current sources to make a failure go away.
// It uses no unit newer than that commit, which is what makes this possible.

uses
  SysUtils, Classes, Holon.PRNG, Holon.PRNG.MiddleSquare, Holon.PRNG.Lehmer,
  Holon.PRNG.LCG, Holon.PRNG.LFG, Holon.PRNG.LFSR, Holon.PRNG.BBS,
  Holon.PRNG.ACORN, Holon.PRNG.MIXMAX, Holon.PRNG.AWC, Holon.PRNG.SWB,
  Holon.PRNG.KISS, Holon.PRNG.MWC, Holon.PRNG.CMWC, Holon.PRNG.MT19937,
  Holon.PRNG.Xorshift, Holon.PRNG.JSF, Holon.PRNG.SplitMix, Holon.PRNG.PCG,
  Holon.PRNG.RCB, Holon.PRNG.Mulberry32, Holon.PRNG.MSWS,
  Holon.PRNG.XorshiftRPlus, Holon.PRNG.Xoroshiro128Plus, Holon.PRNG.Squares,
  Holon.PRNG.LXM, Holon.PRNG.CWG;

type
  TSeedAccess = class(TCustomPRNG);

const
  Header = 'Generator,Param,Seed,Digest';
  Seeds: array[0..5] of UInt64 = (0, 1, 2, 12345, UInt64($FFFFFFFFFFFFFFFF),
    UInt64($DEADBEEFCAFEBABE));
  // Crosses 64 MT19937 refills and 9 passes over CMWC's 4096-word table.
  Draws = 40000;
  // Moduli above 32 bits take the shift-add path, 64 steps per bit.
  WideBBSDraws = 200;

var
  Lines: TStringList;

procedure Mix(var H: UInt64; V: UInt64);
begin
  H := (H xor V) * UInt64($100000001B3);
end;

// Next64 is not virtual, so the 64-bit classes are told apart here. Returns
// False for a class with no native output besides Next.
function DrawNative(G: TCustomPRNG; out V: UInt64): Boolean;
begin
  Result := True;
  V := 0;
  if G is TSplitMix64 then V := TSplitMix64(G).Next64
  else if G is TLXM then V := TLXM(G).Next64
  else if G is TXoroshiro128Plus then V := TXoroshiro128Plus(G).Next64
  else if G is TXorshiftRPlus then V := TXorshiftRPlus(G).Next64
  else if G is TCollatzWeyl then V := TCollatzWeyl(G).Next64
  else if G is TBitPRNG then V := TBitPRNG(G).NextBit
  else Result := False;
end;

procedure Add(const AName: string; AParam, ASeed: UInt64; G: TCustomPRNG;
  ACount: Integer = Draws);
var
  H, V: UInt64;
  i: Integer;
begin
  try
    H := UInt64($CBF29CE484222325);
    for i := 1 to ACount do
      Mix(H, G.Next);
    TSeedAccess(G).SetSeed(987654321);
    for i := 1 to ACount div 4 do
      Mix(H, G.Next);
    for i := 1 to ACount div 4 do
    begin
      if not DrawNative(G, V) then
        Break;
      Mix(H, V);
      // Alternating catches a fast path that leaves stale state behind.
      Mix(H, G.Next);
    end;
    Lines.Add(AName + ',' + UIntToStr(AParam) + ',' + UIntToStr(ASeed) + ',' +
      IntToHex(Int64(H), 16));
  finally
    G.Free;
  end;
end;

procedure AddSeed(S: UInt64);
var
  p: Integer;
  K: UInt64;
begin
  for p := 1 to 4 do
    Add('middle_square', 2 * p, S, TMiddleSquare.Create(S, 2 * p));
  for p := 0 to 1 do Add('lehmer', p, S, TLehmer.Create(S, p));
  for p := 0 to LCGPresetCount - 1 do
    Add('lcg', p, S, TLinearCongruential.Create(S, UInt64(p)));
  for p := 0 to 1 do Add('lfg', p, S, TLaggedFibonacci.Create(S, p));
  K := DefaultLFSRPolynomial;
  Add('lfsr', K, S, TLFSR.Create(S, K));
  K := UInt64($FFFFFFFF);
  Add('lfsr', K, S, TLFSR.Create(S, K));
  K := 253;                                   // 11 * 23
  Add('bbs', K, S, TBlumBlumShub.Create(S, K));
  K := UInt64(4294967291);                    // just inside 32 bits
  Add('bbs', K, S, TBlumBlumShub.Create(S, K));
  K := UInt64(4294967297);                    // just outside
  Add('bbs', K, S, TBlumBlumShub.Create(S, K), WideBBSDraws);
  K := MaxBlumModulus;
  Add('bbs', K, S, TBlumBlumShub.Create(S, K), WideBBSDraws);
  Add('acorn', 1, S, TACORN.Create(S, 1));
  Add('acorn', 10, S, TACORN.Create(S, 10));
  Add('acorn', 64, S, TACORN.Create(S, 64));
  Add('mixmax', 0, S, TMIXMAX.Create(S, 0));
  Add('awc', 0, S, TAddWithCarry.Create(S, 0));
  Add('swb', 0, S, TSubtractWithBorrow.Create(S, 0));
  Add('kiss', 0, S, TKISS.Create(S, 0));
  K := UInt64(4294957665);
  Add('mwc', K, S, TMultiplyWithCarry.Create(S, K));
  Add('mwc', 698769069, S, TMultiplyWithCarry.Create(S, 698769069));
  Add('cmwc', 0, S, TComplementaryMWC.Create(S, 0));
  Add('mt19937', 0, S, TMersenneTwister.Create(S, 0));
  for p := 0 to 2 do Add('xorshift', p, S, TXorshift.Create(S, p));
  Add('jsf', 0, S, TJSF.Create(S, 0));
  K := DefaultSplitMixGamma;
  Add('splitmix', K, S, TSplitMix64.Create(S, K));
  Add('splitmix', 12345, S, TSplitMix64.Create(S, 12345));
  Add('pcg32', 0, S, TPCG32.Create(S, 0));
  Add('pcg32', 54, S, TPCG32.Create(S, 54));
  for p := 0 to 1 do Add('rcb', p, S, TRandomCycleBit.Create(S, p));
  Add('mulberry32', 0, S, TMulberry32.Create(S, 0));
  K := DefaultMswsKey;
  Add('msws', K, S, TMiddleSquareWeyl.Create(S, K));
  Add('xorshiftr_plus', 0, S, TXorshiftRPlus.Create(S, 0));
  Add('xoroshiro128plus', 0, S, TXoroshiro128Plus.Create(S, 0));
  K := DefaultSquaresKey;
  Add('squares', K, S, TSquares.Create(S, K));
  Add('lxm', 0, S, TLXM.Create(S, 0));
  Add('lxm', 1, S, TLXM.Create(S, 1));
  Add('cwg', 0, S, TCollatzWeyl.Create(S, 0));
end;

procedure Compare;
var
  Expected: TStringList;
  i: Integer;
begin
  Expected := TStringList.Create;
  try
    Expected.LoadFromFile(ExtractFilePath(ParamStr(0)) +
      '../tests/data/stream_digests.csv');
    if (Lines.Count < 2) or (Expected.Count <> Lines.Count) then
      raise Exception.CreateFmt('stream_digests.csv has %d lines, expected %d',
        [Expected.Count, Lines.Count]);
    for i := 0 to Lines.Count - 1 do
      if Trim(Expected[i]) <> Lines[i] then
        raise Exception.CreateFmt('line %d: expected %s, got %s',
          [i + 1, Trim(Expected[i]), Lines[i]]);
  finally
    Expected.Free;
  end;
end;

var
  i: Integer;
begin
  try
    Lines := TStringList.Create;
    try
      Lines.Add(Header);
      for i := Low(Seeds) to High(Seeds) do
        AddSeed(Seeds[i]);
      if ParamStr(1) = '--print' then
      begin
        for i := 0 to Lines.Count - 1 do
          Writeln(Lines[i]);
        Exit;
      end;
      Compare;
      Writeln(Format('streams: %d digests match the pre-optimization sources.',
        [Lines.Count - 1]));
    finally
      Lines.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln('streams failed: ', E.Message);
      Halt(1);
    end;
  end;
end.
