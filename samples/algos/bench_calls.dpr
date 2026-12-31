program bench_calls;

{$I ../../src/Holon.PRNG.inc}

// Splits the per-draw cost of a trivial generator (xorshift32) into its parts, to
// show where a compiler's call overhead goes: the same recurrence run (1) inline
// in the loop, no call at all; (2) through a class-typed reference, one virtual
// call per draw; (3) through IPRNG, one interface call per draw. Prints
// path,ns_per_draw_x100,checksum, like bench_prng. Build with optimization on.

uses
  SysUtils, Classes,
  Holon.PRNG in '../../src/Holon.PRNG.pas',
  Holon.PRNG.Interfaces in '../../src/Holon.PRNG.Interfaces.pas',
  Holon.PRNG.Xorshift in '../../src/Holon.PRNG.Xorshift.pas',
  Holon.PRNG.Provider in '../../src/Holon.PRNG.Provider.pas';

const
  Batch = 1000000;
  MinMs = 400;

function Ns100(AElapsed, ADraws: Int64): Int64;
begin
  Result := (AElapsed * 100000000) div ADraws;
end;

// (1) The xorshift32 recurrence inline: the floor, with no call to pay for.
function RunInline(out ASink: UInt32): Int64;
var
  i: Integer;
  X, Acc: UInt32;
  Draws, Start, Elapsed: Int64;
begin
  X := 2463534242;
  Acc := 0;
  Draws := 0;
  Start := Int64(TThread.GetTickCount64);
  repeat
    for i := 1 to Batch do
    begin
      X := X xor (X shl 13);
      X := X xor (X shr 17);
      X := X xor (X shl 5);
      Acc := Acc xor X;
    end;
    Draws := Draws + Batch;
    Elapsed := Int64(TThread.GetTickCount64) - Start;
  until Elapsed >= MinMs;
  ASink := Acc;
  Result := Ns100(Elapsed, Draws);
end;

// (2) A class-typed reference: a virtual call on TCustomPRNG.Next.
function RunClass(out ASink: UInt32): Int64;
var
  i: Integer;
  G: TCustomPRNG;
  Acc: UInt32;
  Draws, Start, Elapsed: Int64;
begin
  G := TXorshift.Create(2463534242, 0);
  try
    Acc := 0;
    Draws := 0;
    Start := Int64(TThread.GetTickCount64);
    repeat
      for i := 1 to Batch do
        Acc := Acc xor G.Next;
      Draws := Draws + Batch;
      Elapsed := Int64(TThread.GetTickCount64) - Start;
    until Elapsed >= MinMs;
  finally
    G.Free;
  end;
  ASink := Acc;
  Result := Ns100(Elapsed, Draws);
end;

// (3) An interface reference, as Holon.PRNG.Provider hands them out.
function RunIntf(const G: IPRNG; out ASink: UInt32): Int64;
var
  i: Integer;
  Acc: UInt32;
  Draws, Start, Elapsed: Int64;
begin
  Acc := 0;
  Draws := 0;
  Start := Int64(TThread.GetTickCount64);
  repeat
    for i := 1 to Batch do
      Acc := Acc xor G.Next;
    Draws := Draws + Batch;
    Elapsed := Int64(TThread.GetTickCount64) - Start;
  until Elapsed >= MinMs;
  ASink := Acc;
  Result := Ns100(Elapsed, Draws);
end;

var
  Sink: UInt32;
  Intf: IPRNG;
begin
  Writeln('path,ns_per_draw_x100,sink');
  Writeln('inline,' + IntToStr(RunInline(Sink)) + ',' + IntToStr(Int64(Sink)));
  Writeln('class,' + IntToStr(RunClass(Sink)) + ',' + IntToStr(Int64(Sink)));
  // Built by the provider and never touched as a class, per the lifetime rule.
  Intf := CreatePRNG('xorshift', 2463534242, 0);
  Writeln('interface,' + IntToStr(RunIntf(Intf, Sink)) + ',' + IntToStr(Int64(Sink)));
end.
