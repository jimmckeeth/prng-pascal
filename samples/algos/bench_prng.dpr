program bench_prng;

{$I ../../src/Holon.PRNG.inc}

// Times every generator three ways, because how a generator is called changes
// what is measured:
//
//   iface  Next through IPRNG, as Holon.PRNG.Provider hands generators out.
//   class  Next through a TCustomPRNG reference: one virtual call, no interface.
//          This is the comparison with the RTL's Random, which is a plain
//          routine, and what samples/benchmark/cli/prng_bench measures.
//   fill   IPRNG.Fill over a 1024-value buffer: one interface call per 1024
//          draws, so the dispatch cost is spread out. Reported per draw.
//
// and the compiler's own Random(MaxInt) for reference. Output is one CSV line
// per generator:  name,iface_ns_x100,class_ns_x100,fill_ns_x100,checksum
//
// The checksum folds the first 100,000 draws of a fixed seed. All three paths
// must produce the same one (the program halts if they do not), and two builds
// that agree on it produce the same stream. Each timing repeats batches until
// at least 300 ms have elapsed. Build with optimization on.

uses
  SysUtils, Classes,
  Holon.PRNG in '../../src/Holon.PRNG.pas',
  Holon.PRNG.Interfaces in '../../src/Holon.PRNG.Interfaces.pas',
  Holon.PRNG.Provider in '../../src/Holon.PRNG.Provider.pas',
  Holon.PRNG.MiddleSquare in '../../src/Holon.PRNG.MiddleSquare.pas',
  Holon.PRNG.Lehmer in '../../src/Holon.PRNG.Lehmer.pas',
  Holon.PRNG.LCG in '../../src/Holon.PRNG.LCG.pas',
  Holon.PRNG.LFG in '../../src/Holon.PRNG.LFG.pas',
  Holon.PRNG.LFSR in '../../src/Holon.PRNG.LFSR.pas',
  Holon.PRNG.BBS in '../../src/Holon.PRNG.BBS.pas',
  Holon.PRNG.ACORN in '../../src/Holon.PRNG.ACORN.pas',
  Holon.PRNG.MIXMAX in '../../src/Holon.PRNG.MIXMAX.pas',
  Holon.PRNG.AWC in '../../src/Holon.PRNG.AWC.pas',
  Holon.PRNG.SWB in '../../src/Holon.PRNG.SWB.pas',
  Holon.PRNG.KISS in '../../src/Holon.PRNG.KISS.pas',
  Holon.PRNG.MWC in '../../src/Holon.PRNG.MWC.pas',
  Holon.PRNG.CMWC in '../../src/Holon.PRNG.CMWC.pas',
  Holon.PRNG.MT19937 in '../../src/Holon.PRNG.MT19937.pas',
  Holon.PRNG.Xorshift in '../../src/Holon.PRNG.Xorshift.pas',
  Holon.PRNG.JSF in '../../src/Holon.PRNG.JSF.pas',
  Holon.PRNG.SplitMix in '../../src/Holon.PRNG.SplitMix.pas',
  Holon.PRNG.PCG in '../../src/Holon.PRNG.PCG.pas',
  Holon.PRNG.RCB in '../../src/Holon.PRNG.RCB.pas',
  Holon.PRNG.Mulberry32 in '../../src/Holon.PRNG.Mulberry32.pas',
  Holon.PRNG.MSWS in '../../src/Holon.PRNG.MSWS.pas',
  Holon.PRNG.XorshiftRPlus in '../../src/Holon.PRNG.XorshiftRPlus.pas',
  Holon.PRNG.Xoroshiro128Plus in '../../src/Holon.PRNG.Xoroshiro128Plus.pas',
  Holon.PRNG.Squares in '../../src/Holon.PRNG.Squares.pas',
  Holon.PRNG.LXM in '../../src/Holon.PRNG.LXM.pas',
  Holon.PRNG.CWG in '../../src/Holon.PRNG.CWG.pas';

type
  TClassFactory = function(ASeed, AParam: UInt64): TCustomPRNG;

  TBenchParam = record
    Name: string;
    Seed: UInt64;
    Param: UInt64;
    Make: TClassFactory;
  end;

{ Class-typed construction, one per generator (as samples/benchmark/cli does). }

function NewMiddleSquare(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMiddleSquare.Create(ASeed, Integer(AParam)); end;
function NewLehmer(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TLehmer.Create(ASeed, AParam); end;
function NewLCG(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TLinearCongruential.Create(ASeed, AParam); end;
function NewLFG(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TLaggedFibonacci.Create(ASeed, AParam); end;
function NewLFSR(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TLFSR.Create(ASeed, AParam); end;
function NewBBS(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TBlumBlumShub.Create(ASeed, AParam); end;
function NewACORN(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TACORN.Create(ASeed, AParam); end;
function NewMIXMAX(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMIXMAX.Create(ASeed, AParam); end;
function NewAWC(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TAddWithCarry.Create(ASeed, AParam); end;
function NewSWB(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TSubtractWithBorrow.Create(ASeed, AParam); end;
function NewKISS(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TKISS.Create(ASeed, AParam); end;
function NewMWC(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMultiplyWithCarry.Create(ASeed, AParam); end;
function NewCMWC(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TComplementaryMWC.Create(ASeed, AParam); end;
function NewMT(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMersenneTwister.Create(ASeed, AParam); end;
function NewXorshift(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TXorshift.Create(ASeed, AParam); end;
function NewJSF(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TJSF.Create(ASeed, AParam); end;
function NewSplitMix(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TSplitMix64.Create(ASeed, AParam); end;
function NewPCG32(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TPCG32.Create(ASeed, AParam); end;
function NewRCB(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TRandomCycleBit.Create(ASeed, AParam); end;
function NewMulberry32(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMulberry32.Create(ASeed, AParam); end;
function NewMSWS(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMiddleSquareWeyl.Create(ASeed, AParam); end;
function NewXorshiftRPlus(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TXorshiftRPlus.Create(ASeed, AParam); end;
function NewXoroshiro(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TXoroshiro128Plus.Create(ASeed, AParam); end;
function NewSquares(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TSquares.Create(ASeed, AParam); end;
function NewLXM(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TLXM.Create(ASeed, AParam); end;
function NewCWG(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TCollatzWeyl.Create(ASeed, AParam); end;

const
  // A (seed, param) pair each generator accepts: the first row of its fixture.
  BenchParams: array[0..25] of TBenchParam = (
    (Name: 'middle_square';     Seed: 1234;       Param: 4;                          Make: NewMiddleSquare),
    (Name: 'lehmer';            Seed: 1;          Param: 0;                          Make: NewLehmer),
    (Name: 'lcg';               Seed: 1;          Param: 7;                          Make: NewLCG),
    (Name: 'lfg';               Seed: 12345;      Param: 0;                          Make: NewLFG),
    (Name: 'lfsr';              Seed: 1;          Param: 2149580803;                 Make: NewLFSR),
    (Name: 'bbs';               Seed: 4;          Param: 133;                        Make: NewBBS),
    (Name: 'acorn';             Seed: 12345;      Param: 10;                         Make: NewACORN),
    (Name: 'mixmax';            Seed: 1;          Param: 0;                          Make: NewMIXMAX),
    (Name: 'awc';               Seed: 12345;      Param: 0;                          Make: NewAWC),
    (Name: 'swb';               Seed: 12345;      Param: 0;                          Make: NewSWB),
    (Name: 'kiss';              Seed: 12345;      Param: 0;                          Make: NewKISS),
    (Name: 'mwc';               Seed: 12345;      Param: 4294957665;                 Make: NewMWC),
    (Name: 'cmwc';              Seed: 12345;      Param: 0;                          Make: NewCMWC),
    (Name: 'mt19937';           Seed: 5489;       Param: 0;                          Make: NewMT),
    (Name: 'xorshift';          Seed: 2463534242; Param: 0;                          Make: NewXorshift),
    (Name: 'jsf';               Seed: 12345;      Param: 0;                          Make: NewJSF),
    (Name: 'splitmix';          Seed: 0;          Param: UInt64($9E3779B97F4A7C15);  Make: NewSplitMix),
    (Name: 'pcg32';             Seed: 42;         Param: 54;                         Make: NewPCG32),
    (Name: 'rcb';               Seed: 12345;      Param: 0;                          Make: NewRCB),
    (Name: 'mulberry32';        Seed: 0;          Param: 0;                          Make: NewMulberry32),
    (Name: 'msws';              Seed: 0;          Param: 4294967297;                 Make: NewMSWS),
    (Name: 'xorshiftr_plus';    Seed: 12345;      Param: 0;                          Make: NewXorshiftRPlus),
    (Name: 'xoroshiro128plus';  Seed: 12345;      Param: 0;                          Make: NewXoroshiro),
    (Name: 'squares';           Seed: 0;          Param: UInt64(6092418036032492183); Make: NewSquares),
    (Name: 'lxm';               Seed: 12345;      Param: 0;                          Make: NewLXM),
    (Name: 'cwg';               Seed: 12345;      Param: 0;                          Make: NewCWG)
  );

  Batch = 100000;
  FillSize = 1024;
  MinMs = 300;

// Nanoseconds per draw times 100 (two decimals) from elapsed ms and draws.
function Ns100(AElapsed, ADraws: Int64): Int64;
begin
  Result := (AElapsed * 100000000) div ADraws;
end;

function Now_: Int64;
begin
  Result := Int64(TThread.GetTickCount64);
end;

{ The first Batch draws of a fixed stream folded to one value, per path. }

function SumIface(const G: IPRNG): UInt32;
var
  i: Integer;
begin
  Result := 0;
  for i := 1 to Batch do
    Result := (Result * 31) xor G.Next;
end;

function SumClass(G: TCustomPRNG): UInt32;
var
  i: Integer;
begin
  Result := 0;
  for i := 1 to Batch do
    Result := (Result * 31) xor G.Next;
end;

function SumFill(const G: IPRNG): UInt32;
var
  Buf: array of UInt32;
  i, n, Left: Integer;
begin
  SetLength(Buf, FillSize);
  Result := 0;
  Left := Batch;
  while Left > 0 do
  begin
    n := FillSize;
    if n > Left then
    begin
      SetLength(Buf, Left);
      n := Left;
    end;
    G.Fill(Buf);
    for i := 0 to n - 1 do
      Result := (Result * 31) xor Buf[i];
    Dec(Left, n);
  end;
end;

{ Timed loops. Each returns ns per draw x 100. }

function TimeIface(const G: IPRNG): Int64;
var
  i: Integer;
  Draws, Start, Elapsed: Int64;
  Acc: UInt32;
begin
  Acc := 0;
  Draws := 0;
  Start := Now_;
  repeat
    for i := 1 to Batch do
      Acc := Acc xor G.Next;
    Draws := Draws + Batch;
    Elapsed := Now_ - Start;
  until Elapsed >= MinMs;
  if Acc = 1 then Writeln('');  // keep Acc live
  Result := Ns100(Elapsed, Draws);
end;

function TimeClass(G: TCustomPRNG): Int64;
var
  i: Integer;
  Draws, Start, Elapsed: Int64;
  Acc: UInt32;
begin
  Acc := 0;
  Draws := 0;
  Start := Now_;
  repeat
    for i := 1 to Batch do
      Acc := Acc xor G.Next;
    Draws := Draws + Batch;
    Elapsed := Now_ - Start;
  until Elapsed >= MinMs;
  if Acc = 1 then Writeln('');
  Result := Ns100(Elapsed, Draws);
end;

function TimeFill(const G: IPRNG): Int64;
var
  Buf: array of UInt32;
  i: Integer;
  Draws, Start, Elapsed: Int64;
  Acc: UInt32;
begin
  SetLength(Buf, FillSize);
  Acc := 0;
  Draws := 0;
  Start := Now_;
  repeat
    for i := 1 to Batch div FillSize do
    begin
      G.Fill(Buf);
      Acc := Acc xor Buf[0] xor Buf[FillSize - 1];
    end;
    Draws := Draws + (Batch div FillSize) * FillSize;
    Elapsed := Now_ - Start;
  until Elapsed >= MinMs;
  if Acc = 1 then Writeln('');
  Result := Ns100(Elapsed, Draws);
end;

// The compiler's own Random: a plain routine, no object and no interface.
function TimeRTLRandom: Int64;
var
  i: Integer;
  Draws, Start, Elapsed: Int64;
  Acc: UInt32;
begin
  Acc := 0;
  Draws := 0;
  Start := Now_;
  repeat
    for i := 1 to Batch do
      Acc := Acc xor UInt32(Random(MaxInt));
    Draws := Draws + Batch;
    Elapsed := Now_ - Start;
  until Elapsed >= MinMs;
  if Acc = 1 then Writeln('');
  Result := Ns100(Elapsed, Draws);
end;

var
  i: Integer;
  Intf: IPRNG;
  Obj: TCustomPRNG;
  SumI, SumC, SumF: UInt32;
  NsI, NsC, NsF: Int64;
begin
  Writeln('name,iface_ns_x100,class_ns_x100,fill_ns_x100,checksum');
  for i := Low(BenchParams) to High(BenchParams) do
  begin
    // The class-typed and interface-typed generators are separate instances, so
    // no object is ever reachable through both lifetime paths (see CLAUDE.md).
    Obj := BenchParams[i].Make(BenchParams[i].Seed, BenchParams[i].Param);
    try
      SumC := SumClass(Obj);
      Obj.Free;
      Obj := BenchParams[i].Make(BenchParams[i].Seed, BenchParams[i].Param);
      NsC := TimeClass(Obj);
    finally
      Obj.Free;
    end;

    Intf := CreatePRNG(BenchParams[i].Name, BenchParams[i].Seed, BenchParams[i].Param);
    SumI := SumIface(Intf);
    Intf := CreatePRNG(BenchParams[i].Name, BenchParams[i].Seed, BenchParams[i].Param);
    NsI := TimeIface(Intf);

    Intf := CreatePRNG(BenchParams[i].Name, BenchParams[i].Seed, BenchParams[i].Param);
    SumF := SumFill(Intf);
    Intf := CreatePRNG(BenchParams[i].Name, BenchParams[i].Seed, BenchParams[i].Param);
    NsF := TimeFill(Intf);

    if (SumI <> SumC) or (SumF <> SumC) then
    begin
      Writeln('MISMATCH ' + BenchParams[i].Name + ': iface/class/fill streams differ');
      Halt(1);
    end;
    Writeln(BenchParams[i].Name + ',' + IntToStr(NsI) + ',' + IntToStr(NsC) + ',' +
      IntToStr(NsF) + ',' + IntToStr(Int64(SumC)));
  end;
  Writeln('rtl_random,0,' + IntToStr(TimeRTLRandom) + ',0,0');
end.
