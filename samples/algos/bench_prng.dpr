program bench_prng;

{$I ../../src/Holon.PRNG.inc}

// Times Next on every registered generator, through Holon.PRNG.Provider's IPRNG
// (so each figure includes one interface call per draw, equally for all), and
// prints one CSV line per generator:  name,ns_per_draw_x100,checksum
//
// The checksum folds the first 100,000 draws of a fixed seed, so two builds
// that agree on it produce the same stream -- a check that a platform (Win32,
// say) is not just fast but right. Timing then repeats batches until at least
// 300 ms have elapsed, so slow generators (BBS) and fast ones both get a
// meaningful sample. Build for a release configuration; debug builds measure
// the build, not the generator.

uses
  SysUtils, Classes,
  Holon.PRNG in '../../src/Holon.PRNG.pas',
  Holon.PRNG.Interfaces in '../../src/Holon.PRNG.Interfaces.pas',
  Holon.PRNG.Provider in '../../src/Holon.PRNG.Provider.pas';

type
  TBenchParam = record
    Name: string;
    Seed: UInt64;
    Param: UInt64;
  end;

const
  // A (seed, param) pair each generator accepts: the first row of its fixture.
  BenchParams: array[0..25] of TBenchParam = (
    (Name: 'middle_square';     Seed: 1234;       Param: 4),
    (Name: 'lehmer';            Seed: 1;          Param: 0),
    (Name: 'lcg';               Seed: 1;          Param: 7),
    (Name: 'lfg';               Seed: 12345;      Param: 0),
    (Name: 'lfsr';              Seed: 1;          Param: 2149580803),
    (Name: 'bbs';               Seed: 4;          Param: 133),
    (Name: 'acorn';             Seed: 12345;      Param: 10),
    (Name: 'mixmax';            Seed: 1;          Param: 0),
    (Name: 'awc';               Seed: 12345;      Param: 0),
    (Name: 'swb';               Seed: 12345;      Param: 0),
    (Name: 'kiss';              Seed: 12345;      Param: 0),
    (Name: 'mwc';               Seed: 12345;      Param: 4294957665),
    (Name: 'cmwc';              Seed: 12345;      Param: 0),
    (Name: 'mt19937';           Seed: 5489;       Param: 0),
    (Name: 'xorshift';          Seed: 2463534242; Param: 0),
    (Name: 'jsf';               Seed: 12345;      Param: 0),
    (Name: 'splitmix';          Seed: 0;          Param: UInt64($9E3779B97F4A7C15)),
    (Name: 'pcg32';             Seed: 42;         Param: 54),
    (Name: 'rcb';               Seed: 12345;      Param: 0),
    (Name: 'mulberry32';        Seed: 0;          Param: 0),
    (Name: 'msws';              Seed: 0;          Param: 4294967297),
    (Name: 'xorshiftr_plus';    Seed: 12345;      Param: 0),
    (Name: 'xoroshiro128plus';  Seed: 12345;      Param: 0),
    (Name: 'squares';           Seed: 0;          Param: UInt64(6092418036032492183)),
    (Name: 'lxm';               Seed: 12345;      Param: 0),
    (Name: 'cwg';               Seed: 12345;      Param: 0)
  );

  Batch = 100000;
  MinMs = 300;

function Checksum(const APRNG: IPRNG): UInt32;
var
  i: Integer;
begin
  Result := 0;
  for i := 1 to Batch do
    Result := (Result * 31) xor APRNG.Next;
end;

// Draws until MinMs has elapsed; returns nanoseconds per draw times 100.
function TimeIt(const APRNG: IPRNG; out ASink: UInt32): Int64;
var
  i: Integer;
  Draws, Start, Elapsed: Int64;
  Acc: UInt32;
begin
  Acc := 0;
  Draws := 0;
  Start := Int64(TThread.GetTickCount64);
  repeat
    for i := 1 to Batch do
      Acc := Acc xor APRNG.Next;
    Draws := Draws + Batch;
    Elapsed := Int64(TThread.GetTickCount64) - Start;
  until Elapsed >= MinMs;
  ASink := Acc;
  // ms -> ns is 1e6; times 100 for two decimals.
  Result := (Elapsed * 100000000) div Draws;
end;

var
  i: Integer;
  PRNG: IPRNG;
  Sink: UInt32;
  NsX100: Int64;
begin
  Writeln('name,ns_per_draw_x100,checksum');
  for i := Low(BenchParams) to High(BenchParams) do
  begin
    PRNG := CreatePRNG(BenchParams[i].Name, BenchParams[i].Seed, BenchParams[i].Param);
    Sink := Checksum(PRNG);
    NsX100 := TimeIt(PRNG, Sink);
    Writeln(BenchParams[i].Name + ',' + IntToStr(NsX100) + ',' + IntToStr(Int64(Checksum(
      CreatePRNG(BenchParams[i].Name, BenchParams[i].Seed, BenchParams[i].Param)))));
  end;
end.
