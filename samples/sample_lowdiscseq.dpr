program sample_lowdiscseq;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

// Demonstrates the low-discrepancy sequence family: unlike samples/sample_all,
// these generators are deterministic (no seed), reference-counted (no .Free),
// and produce real values in [0, 1) rather than UInt32 -- structurally
// different enough from Holon.PRNG.* that they get their own sample rather
// than a row in sample_all.

uses
  SysUtils,
  Holon.LowDiscSeq.Interfaces in '../src/Holon.LowDiscSeq.Interfaces.pas',
  Holon.LowDiscSeq.Core in '../src/Holon.LowDiscSeq.Core.pas',
  Holon.LowDiscSeq.VanDerCorput in '../src/Holon.LowDiscSeq.VanDerCorput.pas',
  Holon.LowDiscSeq.Halton in '../src/Holon.LowDiscSeq.Halton.pas';

var
  Axis: IQuasiRandomSequence;
  Stream: IQuasiRandomPointStream;
  Point: TQuasiRandomPoint;
  i, j: Integer;
  Line: string;
begin
  Writeln('Van der Corput, base 2, first 8 terms:');
  Axis := NewVanDerCorput(2);
  Write('  ');
  for i := 1 to 8 do
    Write(Format('%0.6f ', [Axis.NextSample]));
  Writeln;
  Writeln;

  Writeln('Van der Corput, base 3, first 8 terms:');
  Axis := NewVanDerCorput(3);
  Write('  ');
  for i := 1 to 8 do
    Write(Format('%0.6f ', [Axis.NextSample]));
  Writeln;
  Writeln;

  Writeln('Halton sequence, 3 dimensions (bases 2, 3, 5), first 5 points:');
  Stream := NewHaltonSequence(3);
  for i := 1 to 5 do
  begin
    Point := Stream.NextPoint;
    Line := '';
    for j := 0 to High(Point) do
      Line := Line + Format('%0.6f ', [Point[j]]);
    Writeln('  ', Line);
  end;
  // No .Free anywhere: Axis and Stream are interface references, released
  // automatically when they go out of scope.
end.
