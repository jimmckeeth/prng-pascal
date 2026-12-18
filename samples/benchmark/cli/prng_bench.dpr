program prng_bench;

{$I Holon.PRNG.Bench.inc}
{$APPTYPE CONSOLE}

// Console front end for the PRNG benchmark. All of the measuring lives in the
// Holon.PRNG.Bench.* units, which the FireMonkey front end shares; this program
// only parses the command line, prints progress and writes reports.
//
// Run with --help for the options.

uses
  SysUtils,
  Classes,
  Holon.CPUInfo in 'Holon.CPUInfo.pas',
  Holon.PRNG.Bench.Platform in 'Holon.PRNG.Bench.Platform.pas',
  Holon.PRNG.Bench.Subjects in 'Holon.PRNG.Bench.Subjects.pas',
  Holon.PRNG.Bench.Engine in 'Holon.PRNG.Bench.Engine.pas',
  Holon.PRNG.Bench.Report in 'Holon.PRNG.Bench.Report.pas';

type
  TOptions = record
    Settings: TBenchSettings;
    Sort: TBenchSort;
    AllVariants: Boolean;
    Only: TStringList;      // owned; empty means the default selection
    Exclude: TStringList;   // owned
    ListOnly: Boolean;
    Quiet: Boolean;
    CsvFile: string;
    JsonFile: string;
    MdFile: string;
    Markdown: Boolean;      // --md: console output as Markdown
  end;

  { TConsoleListener }
  // Receives the runner's events and streams one line per measurement.
  TConsoleListener = class
  private
    FStep, FTotal: Integer;
    FQuiet: Boolean;
    FToStdErr: Boolean;     // --md keeps stdout for the report
  public
    procedure Progress(Sender: TObject; AStep, ATotal: Integer;
      ASubject: TBenchSubject; AKind: TBenchKind);
    procedure Measured(Sender: TObject; const AResult: TBenchResult);
  end;

procedure TConsoleListener.Progress(Sender: TObject; AStep, ATotal: Integer;
  ASubject: TBenchSubject; AKind: TBenchKind);
begin
  FStep := AStep;
  FTotal := ATotal;
end;

procedure TConsoleListener.Measured(Sender: TObject; const AResult: TBenchResult);
var
  W: Integer;
begin
  if FQuiet then
    Exit;
  W := Length(IntToStr(FTotal));
  if FToStdErr then
    Writeln(ErrOutput, Format('[%*d/%d] %s', [W, FStep, FTotal,
      FormatResultLine(AResult)]))
  else
    Writeln(Format('[%*d/%d] %s', [W, FStep, FTotal, FormatResultLine(AResult)]));
end;

procedure ShowHelp;
begin
  Writeln('prng_bench -- benchmark every PRNG in Holon.PRNG against the RTL Random');
  Writeln;
  Writeln('Usage: prng_bench [options]');
  Writeln;
  Writeln('Selection');
  Writeln('  -a, --all             include every variant (all 22 LCG presets, etc.)');
  Writeln('  -o, --only TEXT       only subjects whose name/class/group contains TEXT;');
  Writeln('                        repeat or comma-separate for several');
  Writeln('  -x, --exclude TEXT    drop matching subjects (applied after --only)');
  Writeln('  -l, --list            list the subjects that would run, then exit');
  Writeln;
  Writeln('Measurement');
  Writeln('  -k, --kinds LIST      any of next32,next64,init (default: all three)');
  Writeln('  -t, --time MS         target duration of one sample (default 100)');
  Writeln('  -n, --samples N       timed samples per measurement (default 5)');
  Writeln('  -s, --seed N          seed for every generator (default 12345)');
  Writeln('  -q, --quick           20 ms x 3 samples');
  Writeln('      --thorough        250 ms x 9 samples');
  Writeln;
  Writeln('Output');
  Writeln('      --sort ORDER      speed (default), catalog or name');
  Writeln('      --csv FILE        write every result as CSV');
  Writeln('      --json FILE       write results plus environment as JSON');
  Writeln('      --md              print the header and tables as Markdown (progress');
  Writeln('                        goes to stderr, so "> results.md" captures a clean');
  Writeln('                        report); also applies to --list');
  Writeln('      --md-file FILE    write a Markdown report to FILE');
  Writeln('      --silent          no per-measurement lines, only the final tables');
  Writeln('  -h, --help            this text');
  Writeln;
  Writeln('Each figure is the median of the samples, in nanoseconds per call. ''vs RTL''');
  Writeln('is how many times faster than System.Random(MaxInt) a call is.');
{$IFNDEF BENCH_PCG_PASCAL}
  Writeln;
  Writeln('pcg-pascal is not included in this build; define BENCH_PCG_PASCAL to add it.');
{$ENDIF}
end;

procedure Fail(const AMessage: string);
begin
  Writeln(ErrOutput, 'prng_bench: ', AMessage);
  Writeln(ErrOutput, 'Try --help.');
  Halt(2);
end;

procedure AddList(AList: TStringList; const AValue: string);
var
  Parts: TStringList;
  i: Integer;
begin
  Parts := TStringList.Create;
  try
    Parts.StrictDelimiter := True;
    Parts.Delimiter := ',';
    Parts.DelimitedText := AValue;
    for i := 0 to Parts.Count - 1 do
      if Trim(Parts[i]) <> '' then
        AList.Add(Trim(Parts[i]));
  finally
    Parts.Free;
  end;
end;

function ParseKinds(const AValue: string): TBenchKinds;
var
  Parts: TStringList;
  i: Integer;
  K: TBenchKind;
  Found: Boolean;
begin
  Result := [];
  Parts := TStringList.Create;
  try
    AddList(Parts, AValue);
    for i := 0 to Parts.Count - 1 do
    begin
      Found := False;
      for K := Low(TBenchKind) to High(TBenchKind) do
        if SameText(Parts[i], BenchKindNames[K]) then
        begin
          Include(Result, K);
          Found := True;
        end;
      if not Found then
        Fail('unknown kind "' + Parts[i] + '"');
    end;
  finally
    Parts.Free;
  end;
  if Result = [] then
    Fail('--kinds needs at least one of next32,next64,init');
end;

function ParseOptions: TOptions;
var
  i: Integer;
  A: string;

  function Value: string;
  begin
    if i >= ParamCount then
      Fail(A + ' needs a value');
    Inc(i);
    Result := ParamStr(i);
  end;

  function IntValue(AMin: Integer): Integer;
  var
    S: string;
  begin
    S := Value;
    if not TryStrToInt(S, Result) or (Result < AMin) then
      Fail(Format('%s expects an integer >= %d, got "%s"', [A, AMin, S]));
  end;

var
  S: string;
  Seed: UInt64;
  Code: Integer;
  Srt: TBenchSort;
  Found: Boolean;
begin
  Result.Settings := TBenchSettings.Default;
  Result.Sort := bsSpeed;
  Result.AllVariants := False;
  Result.Only := TStringList.Create;
  Result.Exclude := TStringList.Create;
  Result.ListOnly := False;
  Result.Quiet := False;
  Result.CsvFile := '';
  Result.JsonFile := '';
  Result.MdFile := '';
  Result.Markdown := False;

  i := 1;
  while i <= ParamCount do
  begin
    A := ParamStr(i);
    if (A = '-h') or (A = '--help') or (A = '-?') or (A = '/?') then
    begin
      ShowHelp;
      Halt(0);
    end
    else if (A = '-a') or (A = '--all') then
      Result.AllVariants := True
    else if (A = '-o') or (A = '--only') then
      AddList(Result.Only, Value)
    else if (A = '-x') or (A = '--exclude') then
      AddList(Result.Exclude, Value)
    else if (A = '-l') or (A = '--list') then
      Result.ListOnly := True
    else if (A = '-k') or (A = '--kinds') then
      Result.Settings.Kinds := ParseKinds(Value)
    else if (A = '-t') or (A = '--time') then
      Result.Settings.SampleMs := IntValue(1)
    else if (A = '-n') or (A = '--samples') then
      Result.Settings.Samples := IntValue(1)
    else if (A = '-s') or (A = '--seed') then
    begin
      S := Value;
      Val(S, Seed, Code);
      if Code <> 0 then
        Fail('--seed expects an unsigned integer, got "' + S + '"');
      Result.Settings.Seed := Seed;
    end
    else if (A = '-q') or (A = '--quick') then
    begin
      Result.Settings.SampleMs := TBenchSettings.Quick.SampleMs;
      Result.Settings.Samples := TBenchSettings.Quick.Samples;
    end
    else if A = '--thorough' then
    begin
      Result.Settings.SampleMs := TBenchSettings.Thorough.SampleMs;
      Result.Settings.Samples := TBenchSettings.Thorough.Samples;
    end
    else if A = '--sort' then
    begin
      S := Value;
      Found := False;
      for Srt := Low(TBenchSort) to High(TBenchSort) do
        if SameText(S, BenchSortNames[Srt]) then
        begin
          Result.Sort := Srt;
          Found := True;
        end;
      if not Found then
        Fail('--sort expects speed, catalog or name');
    end
    else if A = '--csv' then
      Result.CsvFile := Value
    else if A = '--json' then
      Result.JsonFile := Value
    else if A = '--md' then
      Result.Markdown := True
    else if A = '--md-file' then
      Result.MdFile := Value
    else if A = '--silent' then
      Result.Quiet := True
    else
      Fail('unknown option "' + A + '"');
    Inc(i);
  end;
end;

procedure ApplySelection(ACatalog: TBenchCatalog; const AOptions: TOptions);
var
  i: Integer;
begin
  if AOptions.AllVariants then
    ACatalog.SelectAll
  else
    ACatalog.SelectCanonical;
  if AOptions.Only.Count > 0 then
  begin
    // --only picks from every subject, variants included: '--only lcg' means
    // all 22 presets, not just the default one.
    ACatalog.SelectNone;
    for i := 0 to AOptions.Only.Count - 1 do
      if ACatalog.SelectMatching(AOptions.Only[i], True) = 0 then
        Writeln(ErrOutput, 'prng_bench: warning: --only "', AOptions.Only[i],
          '" matched nothing');
  end;
  for i := 0 to AOptions.Exclude.Count - 1 do
    ACatalog.SelectMatching(AOptions.Exclude[i], False);
end;

function SubjectKinds(S: TBenchSubject): string;
var
  K: TBenchKind;
begin
  Result := '';
  for K := Low(TBenchKind) to High(TBenchKind) do
    if S.Supports(K) then
    begin
      if Result <> '' then
        Result := Result + ',';
      Result := Result + BenchKindNames[K];
    end;
end;

procedure ListSubjectsMarkdown(ACatalog: TBenchCatalog);
var
  i: Integer;
  S: TBenchSubject;
  Mark, Year: string;
begin
  Writeln('| Run | Group | Year | Generator | Measured | Kinds | Note |');
  Writeln('|:-:|---|--:|---|---|---|---|');
  for i := 0 to ACatalog.Count - 1 do
  begin
    S := ACatalog[i];
    if S.Enabled then Mark := 'x' else Mark := '';
    if S.Year > 0 then Year := IntToStr(S.Year) else Year := '';
    Writeln('| ', Mark, ' | ', BenchGroupNames[S.Group], ' | ', Year, ' | ',
      StringReplace(S.DisplayName, '|', '\|', [rfReplaceAll]), ' | `', S.Source,
      '` | ', SubjectKinds(S), ' | ',
      StringReplace(S.Note, '|', '\|', [rfReplaceAll]), ' |');
  end;
  Writeln;
  Writeln(Format('%d of %d selected. `--all` selects every variant.',
    [ACatalog.EnabledCount, ACatalog.Count]));
end;

procedure ListSubjects(ACatalog: TBenchCatalog);
var
  i: Integer;
  S: TBenchSubject;
  Kinds, Mark, Year: string;
begin
  Writeln(Format('%-3s %-12s %-4s  %-40s %-26s %s',
    ['Run', 'Group', 'Year', 'Generator', 'Measured', 'Kinds']));
  Writeln(StringOfChar('-', 102));
  for i := 0 to ACatalog.Count - 1 do
  begin
    S := ACatalog[i];
    Kinds := SubjectKinds(S);
    if S.Enabled then Mark := '[x]' else Mark := '[ ]';
    if S.Year > 0 then Year := IntToStr(S.Year) else Year := '';
    Writeln(Format('%-3s %-12s %-4s  %-40s %-26s %s', [Mark,
      BenchGroupNames[S.Group], Year, S.DisplayName, S.Source, Kinds]));
    if S.Note <> '' then
      Writeln(StringOfChar(' ', 23), '-- ', S.Note);
  end;
  Writeln;
  Writeln(Format('%d of %d selected. --all selects every variant.',
    [ACatalog.EnabledCount, ACatalog.Count]));
end;

procedure SaveText(const AFileName, AText, AWhat: string; AToStdErr: Boolean);
var
  L: TStringList;
begin
  if AFileName = '' then
    Exit;
  L := TStringList.Create;
  try
    L.Text := AText;
    L.SaveToFile(AFileName);
  finally
    L.Free;
  end;
  if AToStdErr then
    Writeln(ErrOutput, AWhat, ' written to ', AFileName)
  else
    Writeln(AWhat, ' written to ', AFileName);
end;

var
  Options: TOptions;
  Catalog: TBenchCatalog;
  Runner: TBenchRunner;
  Listener: TConsoleListener;
  Results: TBenchResultArray;
  Env: TBenchEnvironment;
  K: TBenchKind;
  Table, Elapsed: string;
  Failures, i: Integer;
  T0: Int64;
begin
  try
    Options := ParseOptions;
    Catalog := TBenchCatalog.Create;
    Runner := TBenchRunner.Create(Catalog);
    Listener := TConsoleListener.Create;
    try
      ApplySelection(Catalog, Options);
      if Options.ListOnly then
      begin
        if Options.Markdown then
          ListSubjectsMarkdown(Catalog)
        else
          ListSubjects(Catalog);
        Exit;
      end;
      if Catalog.EnabledCount = 0 then
        Fail('nothing selected');

      Runner.Settings := Options.Settings;
      Runner.OnProgress := Listener.Progress;
      Runner.OnResult := Listener.Measured;
      Listener.FQuiet := Options.Quiet;
      Listener.FToStdErr := Options.Markdown;

      Env := GetBenchEnvironment;
      if Options.Markdown then
      begin
        // The header goes out with the tables at the end, as one Markdown
        // document; meanwhile stderr shows what is running.
        Writeln(ErrOutput, Format('Running %d subjects, %d measurements...',
          [Catalog.EnabledCount, Runner.MeasurementCount]));
      end
      else
      begin
        Writeln('PRNG benchmark');
        Writeln(Env.Summary);
        Writeln(DescribeSettings(Runner.Settings));
        Writeln(Format('%d subjects, %d measurements', [Catalog.EnabledCount,
          Runner.MeasurementCount]));
        if Env.Optimization = 'off' then
          Writeln('WARNING: built without optimization; figures are not representative.');
        Writeln;
      end;

      T0 := TBenchClock.Ticks;
      Results := Runner.Run;
      Elapsed := FmtFloat(TBenchClock.TicksToSeconds(TBenchClock.Ticks - T0), 1);

      Failures := 0;
      for i := 0 to High(Results) do
        if not Results[i].Ok then
          Inc(Failures);

      if Options.Markdown then
      begin
        Write(ResultsToMarkdown(Results, Env, Runner.Settings, Options.Sort));
        Writeln;
        Writeln(Format('%d measurements in %s s, %d failed.',
          [Length(Results), Elapsed, Failures]));
      end
      else
      begin
        Writeln;
        for K := Low(TBenchKind) to High(TBenchKind) do
        begin
          Table := FormatTable(Results, K, Options.Sort);
          if Table <> '' then
          begin
            Write(Table);
            Writeln;
          end;
        end;
        Writeln(Format('%d measurements in %s s, %d failed. (sink %x)',
          [Length(Results), Elapsed, Failures, Runner.Sink and $FFFF]));
      end;

      SaveText(Options.CsvFile, ResultsToCSV(Results), 'CSV',
        Options.Markdown);
      SaveText(Options.JsonFile, ResultsToJSON(Results, Env, Runner.Settings), 'JSON',
        Options.Markdown);
      SaveText(Options.MdFile, ResultsToMarkdown(Results, Env, Runner.Settings,
        Options.Sort), 'Markdown', Options.Markdown);
      if Failures > 0 then
        ExitCode := 1;
    finally
      Listener.Free;
      Runner.Free;
      Catalog.Free;
      Options.Only.Free;
      Options.Exclude.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln(ErrOutput, 'prng_bench: ', E.ClassName, ': ', E.Message);
      ExitCode := 1;
    end;
  end;
end.
