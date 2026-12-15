program test_prng_bench;

{$I ../samples/benchmark/cli/Holon.PRNG.Bench.inc}
{$APPTYPE CONSOLE}

// Tests the UI-free benchmark units: that the catalog covers the library, that
// subjects draw from the generators they claim to, and that the engine and the
// reports handle failure, cancellation and awkward text. It asserts nothing
// about speed, so a loaded machine cannot fail it.
//
// Needs the bench folder on the unit search path (fpc -Fu./samples/benchmark/cli).

uses
  SysUtils, Holon.PRNG, Holon.PRNG.Provider, Holon.PRNG.SplitMix,
  Holon.PRNG.MT19937, Holon.CSPRNG.ISAAC, Holon.PRNG.Bench.Platform,
  Holon.PRNG.Bench.Subjects, Holon.PRNG.Bench.Engine, Holon.PRNG.Bench.Report;

procedure Check(ACondition: Boolean; const AWhat: string);
begin
  if not ACondition then
    raise Exception.Create(AWhat);
end;

procedure CheckContains(const AText, APart, AWhat: string);
begin
  Check(Pos(APart, AText) > 0, AWhat + ': missing ' + APart);
end;

function FindSubject(C: TBenchCatalog; const ASource: string): TBenchSubject;
var
  i: Integer;
begin
  for i := 0 to C.Count - 1 do
    if C[i].Canonical and (C[i].Source = ASource) then
      Exit(C[i]);
  raise Exception.Create('no default subject for ' + ASource);
end;

{ Catalog }

procedure TestCatalogCoverage(C: TBenchCatalog);
var
  i, j, Classes, Defaults: Integer;
  Seen: Boolean;
begin
  // Each library class is listed, with exactly one default configuration. The
  // provider's registry is the independent list of what the library contains.
  Classes := 0;
  for i := 0 to C.Count - 1 do
  begin
    if not (C[i].Group in [bgLibrary, bgCSPRNG]) then
      Continue;
    Seen := False;
    for j := 0 to i - 1 do
      if C[j].Source = C[i].Source then
        Seen := True;
    if Seen then
      Continue;
    if C[i].Group = bgLibrary then
      Inc(Classes);
    Defaults := 0;
    for j := 0 to C.Count - 1 do
      if (C[j].Source = C[i].Source) and C[j].Canonical then
        Inc(Defaults);
    Check(Defaults = 1, Format('%s has %d default subjects', [C[i].Source, Defaults]));
  end;
  Check(Classes = Length(PRNGNames), Format('catalog has %d generator classes, ' +
    'the provider %d', [Classes, Length(PRNGNames)]));
  Check(FindSubject(C, 'TISAAC').Group = bgCSPRNG, 'ISAAC group');
  Check(FindSubject(C, 'TISAAC64').Supports(bkNext64), 'ISAAC-64 has next64');
end;

procedure TestSelection(C: TBenchCatalog);
var
  i, Canonical: Integer;
begin
  Canonical := 0;
  for i := 0 to C.Count - 1 do
    if C[i].Canonical then
      Inc(Canonical);
  Check(C.EnabledCount = Canonical, 'a new catalog selects the defaults');
  C.SelectAll;
  Check(C.EnabledCount = C.Count, 'SelectAll');
  C.SelectNone;
  Check(C.EnabledCount = 0, 'SelectNone');
  Check(C.SelectMatching('  tisaac ', True) = 2, 'match ignores case and blanks');
  Check(C.EnabledCount = 2, 'match enables what it counts');
  Check(C.SelectMatching('isaac-64', False) = 1, 'match by name');
  Check(C.EnabledCount = 1, 'match can disable');
  Check(C.SelectMatching('', True) = 0, 'empty text matches nothing');
  Check(C.SelectMatching('no such generator', True) = 0, 'unknown text');
  C.SelectCanonical;
  Check(C.EnabledCount = Canonical, 'SelectCanonical');
end;

{ Subjects }

procedure TestEverySubjectRuns(C: TBenchCatalog);
const
  N = 700; // past an MT19937 block and two ISAAC blocks
var
  i: Integer;
  K: TBenchKind;
  First: UInt64;
begin
  for i := 0 to C.Count - 1 do
    for K := Low(TBenchKind) to High(TBenchKind) do
      if C[i].Supports(K) then
      begin
        C[i].Prepare(12345);
        try
          First := C[i].Run(K, N, 12345);
          C[i].Prepare(12345);
          Check(C[i].Run(K, N, 12345) = First,
            C[i].DisplayName + ' ' + BenchKindNames[K] + ' is not repeatable');
        finally
          C[i].Release;
        end;
      end;
end;

// The folds must equal what the generators themselves return.
procedure TestFolds(C: TBenchCatalog);
const
  N = 700;
  Seed = 987654321;
var
  S: TBenchSubject;
  I32: TISAAC;
  I64: TISAAC64;
  Split: TSplitMix64;
  MT: TMersenneTwister;
  Acc32: UInt32;
  Acc64: UInt64;
  i: Integer;
begin
  S := FindSubject(C, 'TISAAC');
  I32 := TISAAC.Create(UInt64(Seed));
  try
    Acc32 := 0;
    for i := 1 to N do Acc32 := Acc32 xor I32.Next;
  finally I32.Free; end;
  S.Prepare(Seed);
  Check(S.Run(bkNext32, N, Seed) = Acc32, 'ISAAC next32 fold');
  S.Release;

  S := FindSubject(C, 'TISAAC64');
  I64 := TISAAC64.Create(UInt64(Seed));
  try
    Acc64 := 0;
    for i := 1 to N do Acc64 := Acc64 xor I64.Next64;
  finally I64.Free; end;
  S.Prepare(Seed);
  Check(S.Run(bkNext64, N, Seed) = Acc64, 'ISAAC-64 next64 fold');
  S.Release;
  // Init draws once from each of N consecutive seeds.
  Acc32 := 0;
  for i := 0 to 9 do
  begin
    I64 := TISAAC64.Create(UInt64(Seed + i));
    try Acc32 := Acc32 xor I64.Next; finally I64.Free; end;
  end;
  Check(S.Run(bkInit, 10, Seed) = Acc32, 'ISAAC-64 init fold');

  S := FindSubject(C, 'TSplitMix64');
  Split := TSplitMix64.Create(Seed);
  try
    Acc64 := 0;
    for i := 1 to N do Acc64 := Acc64 xor Split.Next64;
  finally Split.Free; end;
  S.Prepare(Seed);
  Check(S.Run(bkNext64, N, Seed) = Acc64, 'SplitMix next64 fold');
  S.Release;

  S := FindSubject(C, 'TMersenneTwister');
  MT := TMersenneTwister.Create(Seed);
  try
    Acc32 := 0;
    for i := 1 to N do Acc32 := Acc32 xor MT.Next;
  finally MT.Free; end;
  S.Prepare(Seed);
  Check(S.Run(bkNext32, N, Seed) = Acc32, 'MT19937 next32 fold');
  S.Release;
end;

{ Engine }

type
  TFaultySubject = class(TBenchSubject)
  public
    FailPrepare: Boolean;
    procedure Prepare(ASeed: UInt64); override;
  protected
    function DoNext32(ACount: Int64): UInt64; override;
    function DoInit(ACount: Int64; ASeed: UInt64): UInt64; override;
  end;

  TListener = class
    Runner: TBenchRunner;
    CancelAfter: Integer;
    Started, Finished, LastStep, LastTotal: Integer;
    procedure Progress(Sender: TObject; AStep, ATotal: Integer;
      ASubject: TBenchSubject; AKind: TBenchKind);
    procedure Done(Sender: TObject; const AResult: TBenchResult);
  end;

procedure TFaultySubject.Prepare(ASeed: UInt64);
begin
  if FailPrepare then
    raise Exception.Create('cannot prepare');
end;

function TFaultySubject.DoNext32(ACount: Int64): UInt64;
begin
  raise Exception.Create('cannot draw');
end;

function TFaultySubject.DoInit(ACount: Int64; ASeed: UInt64): UInt64;
begin
  raise Exception.Create('cannot init');
end;

procedure TListener.Progress(Sender: TObject; AStep, ATotal: Integer;
  ASubject: TBenchSubject; AKind: TBenchKind);
begin
  Inc(Started);
  Check(AStep = LastStep + 1, 'steps count up one at a time');
  LastStep := AStep;
  LastTotal := ATotal;
end;

procedure TListener.Done(Sender: TObject; const AResult: TBenchResult);
begin
  Inc(Finished);
  if Finished = CancelAfter then
    Runner.Cancel;
end;

function FastSettings: TBenchSettings;
begin
  Result := TBenchSettings.Default;
  Result.SampleMs := 1;
  Result.Samples := 4;   // even, so the median is an average of two
end;

procedure TestEngine(C: TBenchCatalog);
var
  Runner: TBenchRunner;
  L: TListener;
  Bad: TFaultySubject;
  R: TBenchResultArray;
  i, Expected, Failed: Integer;
begin
  Runner := TBenchRunner.Create(C);
  L := TListener.Create;
  try
    L.Runner := Runner;
    Runner.Settings := FastSettings;
    Runner.OnProgress := L.Progress;
    Runner.OnResult := L.Done;

    C.SelectNone;
    C.SelectMatching('TBaselineCounter', True);   // next32, init
    C.SelectMatching('TISAAC', True);             // + next64 on ISAAC-64
    Expected := Runner.MeasurementCount;
    Check(Expected = 7, 'measurement count');
    R := Runner.Run;
    Check(Length(R) = Expected, 'every measurement is returned');
    Check((L.Started = Expected) and (L.Finished = Expected) and
      (L.LastTotal = Expected), 'events match the measurements');
    for i := 0 to High(R) do
    begin
      Check(R[i].Ok, R[i].DisplayName + ' failed: ' + R[i].Error);
      Check((R[i].NsMin <= R[i].NsMedian) and (R[i].NsMedian <= R[i].NsMax) and
        (R[i].NsMin <= R[i].NsMean) and (R[i].NsMean <= R[i].NsMax),
        'statistics are ordered');
      Check((R[i].Samples = 4) and (R[i].OpsPerSample >= 1), 'sample counts');
    end;

    // Cancelling keeps what was measured and stops.
    L.Started := 0; L.Finished := 0; L.LastStep := 0;
    L.CancelAfter := 2;
    R := Runner.Run;
    Check(Runner.Cancelled and (Length(R) = 2), 'cancel returns a partial list');
    // ... and does not stick to the next run.
    L.Started := 0; L.Finished := 0; L.LastStep := 0;
    L.CancelAfter := 0;
    Check(Length(Runner.Run) = Expected, 'a cancelled runner can run again');

    // A failing subject is reported and the others still run.
    Bad := TFaultySubject.Create(2000, 'Faulty', 'draw', 'TFaulty', bgLibrary,
      [bkNext32, bkInit], True, 'a note');
    C.Add(Bad);
    Bad := TFaultySubject.Create(2000, 'Faulty', 'prepare', 'TFaulty', bgLibrary,
      [bkNext32, bkInit], True, 'a note');
    Bad.FailPrepare := True;
    C.Add(Bad);
    C.SelectNone;
    C.SelectMatching('TFaulty', True);
    C.SelectMatching('TBaselineCounter', True);
    L.Started := 0; L.Finished := 0; L.LastStep := 0;
    R := Runner.Run;
    Check((Length(R) = 6) and (L.Started = 6) and (L.Finished = 6),
      'failures are still reported');
    Failed := 0;
    for i := 0 to High(R) do
      if not R[i].Ok then
      begin
        Inc(Failed);
        CheckContains(R[i].Error, 'cannot ', 'error text');
        Check((R[i].Note = 'a note') and R[i].Canonical, 'failed result is described');
      end;
    Check(Failed = 4, 'only the faulty subjects failed');
  finally
    L.Free;
    Runner.Free;
  end;
end;

{ Reports }

function MakeResult(AIndex: Integer; AGroup: TBenchGroup; AKind: TBenchKind;
  const AName, AVariant: string; ANs: Double): TBenchResult;
begin
  Result := Default(TBenchResult);
  Result.SubjectIndex := AIndex;
  Result.Group := AGroup;
  Result.Kind := AKind;
  Result.Name := AName;
  Result.Variant := AVariant;
  Result.DisplayName := AName + ' (' + AVariant + ')';
  Result.NsMedian := ANs;
  Result.NsMean := ANs;
  if ANs <= 0 then
    Result.Error := 'broken, "badly" | twice';
end;

procedure TestReports;
var
  R: TBenchResultArray;
  Idx: TBenchIndexArray;
  Env: TBenchEnvironment;
  S: string;
begin
  SetLength(R, 5);
  R[0] := MakeResult(0, bgLibrary, bkNext32, 'Zed', 'a,b|c', 8);
  R[1] := MakeResult(1, bgLibrary, bkNext32, 'Broken', 'x', 0);
  R[2] := MakeResult(2, bgRTL, bkNext32, 'RTL Random', 'Integer', 4);
  R[3] := MakeResult(3, bgCSPRNG, bkNext32, 'Apple', 'y', 2);
  R[4] := MakeResult(4, bgLibrary, bkNext64, 'Zed', 'w', 1);

  Idx := SortedIndices(R, bkNext32, bsSpeed);
  Check((Length(Idx) = 4) and (Idx[0] = 3) and (Idx[1] = 2) and (Idx[2] = 0) and
    (Idx[3] = 1), 'speed order, failures last');
  Idx := SortedIndices(R, bkNext32, bsName);
  Check((Idx[0] = 3) and (Idx[1] = 1) and (Idx[2] = 2) and (Idx[3] = 0), 'name order');
  Idx := SortedIndices(R, bkNext32, bsCatalog);
  Check((Idx[0] = 0) and (Idx[3] = 3), 'catalog order');

  Check(FindReference(R, bkNext32) = 2, 'reference');
  Check(FindReference(R, bkNext64) = 2, 'next64 falls back to next32');
  Check(FindReference(R, bkInit) = -1, 'init has no fallback');
  Check(Abs(SpeedupVsReference(R, R[3]) - 2) < 1e-12, 'faster than the RTL');
  Check(Abs(SpeedupVsReference(R, R[0]) - 0.5) < 1e-12, 'slower than the RTL');
  Check(SpeedupVsReference(R, R[1]) = 0, 'a failure has no speedup');
  // 2 ns per 4 bytes is 2000 MB/s; init produces no output.
  Check(Abs(R[3].MBPerSecond - 2000) < 1e-6, 'MB/s');

  Check((FmtRate(1234.5) = '1234.5') and (FmtRate(0.5) = '0.500') and
    (FmtRate(0.004) = '0.00400'), 'number formatting');

  S := ResultsToCSV(R);
  CheckContains(S, '"a,b|c"', 'CSV quotes commas');
  CheckContains(S, '"broken, ""badly"" | twice"', 'CSV doubles quotes');
  CheckContains(S, 'next32,Holon.CSPRNG,', 'CSV group');

  Env := GetBenchEnvironment;
  Check((Env.Compiler <> '') and (Env.TimerFrequency > 0) and
    (Env.PointerBits = SizeOf(Pointer) * 8), 'environment');
  S := ResultsToJSON(R, Env, FastSettings);
  CheckContains(S, '"error": "broken, \"badly\" | twice"', 'JSON escapes quotes');
  S := ResultsToMarkdown(R, Env, FastSettings, bsSpeed);
  CheckContains(S, 'a,b\|c', 'Markdown escapes pipes');
  CheckContains(S, 'FAILED: broken', 'Markdown shows failures');
  S := FormatTable(R, bkNext32, bsSpeed);
  CheckContains(S, 'Holon.CSPRNG  ', 'table column fits every group name');
  Check(FormatTable(R, bkInit, bsSpeed) = '', 'no table without results');
end;

procedure RunAll;
var
  C: TBenchCatalog;
begin
  C := TBenchCatalog.Create;
  try
    TestCatalogCoverage(C);
    TestSelection(C);
    TestEverySubjectRuns(C);
    TestFolds(C);
    TestEngine(C);
    TestReports;
    Writeln('bench: catalog, subjects, engine and reports passed.');
  finally
    C.Free;
  end;
end;

begin
  try
    RunAll;
  except
    on E: Exception do
    begin
      Writeln('bench failed: ', E.Message);
      Halt(1);
    end;
  end;
end.
