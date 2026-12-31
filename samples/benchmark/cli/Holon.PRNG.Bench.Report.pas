unit Holon.PRNG.Bench.Report;

{$I Holon.PRNG.Bench.inc}

// Turns results into text: an aligned console table, CSV, JSON and Markdown.
// Every function returns a string and writes nowhere, so the FireMonkey front
// end can put the same output in a memo, a grid or a saved file.
//
// Numbers are always formatted with '.' as the decimal separator, whatever the
// locale, so CSV and JSON stay machine-readable.

interface

uses
  SysUtils, Holon.PRNG.Bench.Subjects, Holon.PRNG.Bench.Engine,
  Holon.PRNG.Bench.Platform;

type
  TBenchSort = (bsSpeed, bsCatalog, bsName);
  TBenchIndexArray = array of Integer;

const
  BenchSortNames: array[TBenchSort] of string = ('speed', 'catalog', 'name');

// Indices into AResults of the entries of AKind, in ASort order. Failed
// measurements sort after the successful ones under bsSpeed.
function SortedIndices(const AResults: TBenchResultArray; AKind: TBenchKind;
  ASort: TBenchSort): TBenchIndexArray;

// The result the 'vs RTL' column compares against: RTL Random(Integer) for the
// same kind, falling back to its Next (32-bit) figure for next64. -1 if absent.
function FindReference(const AResults: TBenchResultArray; AKind: TBenchKind): Integer;

// How many times faster AResult is than the reference (>1 is faster); 0 if
// either is missing or failed.
function SpeedupVsReference(const AResults: TBenchResultArray;
  const AResult: TBenchResult): Double;

// One line per result, for streaming progress as measurements complete.
function FormatResultLine(const AResult: TBenchResult): string;

// An aligned plain-text table of every result of AKind.
function FormatTable(const AResults: TBenchResultArray; AKind: TBenchKind;
  ASort: TBenchSort): string;

function DescribeSettings(const ASettings: TBenchSettings): string;

function ResultsToCSV(const AResults: TBenchResultArray): string;
function ResultsToJSON(const AResults: TBenchResultArray;
  const AEnv: TBenchEnvironment; const ASettings: TBenchSettings): string;
function ResultsToMarkdown(const AResults: TBenchResultArray;
  const AEnv: TBenchEnvironment; const ASettings: TBenchSettings;
  ASort: TBenchSort): string;

// Shorthand number formatting shared with front ends. FmtRate picks the
// decimals from the magnitude, so 0.004 and 1234.5 both stay readable.
function FmtFloat(AValue: Double; ADecimals: Integer): string;
function FmtRate(AValue: Double): string;

implementation

var
  GInvariant: TFormatSettings;

function FmtFloat(AValue: Double; ADecimals: Integer): string;
begin
  Result := FloatToStrF(AValue, ffFixed, 18, ADecimals, GInvariant);
end;

function FmtRate(AValue: Double): string;
begin
  if Abs(AValue) >= 100 then
    Result := FmtFloat(AValue, 1)
  else if Abs(AValue) >= 1 then
    Result := FmtFloat(AValue, 2)
  else if Abs(AValue) >= 0.01 then
    Result := FmtFloat(AValue, 3)
  else
    Result := FmtFloat(AValue, 5);
end;

// Not BoolToStr: its string-pair overload is FPC-only.
function JsonBool(AValue: Boolean): string;
begin
  if AValue then
    Result := 'true'
  else
    Result := 'false';
end;

function PadR(const S: string; AWidth: Integer): string;
begin
  if Length(S) >= AWidth then
    Result := S
  else
    Result := S + StringOfChar(' ', AWidth - Length(S));
end;

function PadL(const S: string; AWidth: Integer): string;
begin
  if Length(S) >= AWidth then
    Result := S
  else
    Result := StringOfChar(' ', AWidth - Length(S)) + S;
end;

function YearText(AYear: Integer): string;
begin
  if AYear > 0 then
    Result := IntToStr(AYear)
  else
    Result := '';
end;

{ Sorting }

function Compare(const A, B: TBenchResult; ASort: TBenchSort): Integer;
begin
  Result := 0;
  case ASort of
    bsSpeed:
      begin
        if A.Ok <> B.Ok then
        begin
          if A.Ok then Result := -1 else Result := 1;
        end
        else if A.NsMedian < B.NsMedian then
          Result := -1
        else if A.NsMedian > B.NsMedian then
          Result := 1;
      end;
    bsName:
      Result := CompareText(A.DisplayName, B.DisplayName);
  end;
  // Catalog order is the tiebreak, and the whole order for bsCatalog.
  if Result = 0 then
    Result := A.SubjectIndex - B.SubjectIndex;
end;

function SortedIndices(const AResults: TBenchResultArray; AKind: TBenchKind;
  ASort: TBenchSort): TBenchIndexArray;
var
  i, j, n, V: Integer;
begin
  SetLength(Result, Length(AResults));
  n := 0;
  for i := 0 to High(AResults) do
    if AResults[i].Kind = AKind then
    begin
      Result[n] := i;
      Inc(n);
    end;
  SetLength(Result, n);
  // Insertion sort: a few dozen entries, and it is stable.
  for i := 1 to n - 1 do
  begin
    V := Result[i];
    j := i - 1;
    while (j >= 0) and (Compare(AResults[Result[j]], AResults[V], ASort) > 0) do
    begin
      Result[j + 1] := Result[j];
      Dec(j);
    end;
    Result[j + 1] := V;
  end;
end;

function FindReference(const AResults: TBenchResultArray; AKind: TBenchKind): Integer;

  function Lookup(K: TBenchKind): Integer;
  var
    i: Integer;
  begin
    for i := 0 to High(AResults) do
      if (AResults[i].Group = bgRTL) and (AResults[i].Variant = 'Integer') and
         (AResults[i].Kind = K) and AResults[i].Ok then
        Exit(i);
    Result := -1;
  end;

begin
  Result := Lookup(AKind);
  if (Result < 0) and (AKind = bkNext64) then
    Result := Lookup(bkNext32);
end;

function SpeedupVsReference(const AResults: TBenchResultArray;
  const AResult: TBenchResult): Double;
var
  Ref: Integer;
begin
  Result := 0;
  if not AResult.Ok then
    Exit;
  Ref := FindReference(AResults, AResult.Kind);
  if Ref >= 0 then
    Result := AResults[Ref].NsMedian / AResult.NsMedian;
end;

{ Text }

function FormatResultLine(const AResult: TBenchResult): string;
begin
  Result := PadR(BenchKindNames[AResult.Kind], 7) + ' ' +
    PadR(AResult.DisplayName, 40) + ' ';
  if AResult.Ok then
    Result := Result + PadL(FmtFloat(AResult.NsMedian, 2), 10) + ' ns/op  ' +
      PadL(FmtRate(AResult.OpsPerSecond / 1e6), 9) + ' M/s  +/-' +
      FmtFloat(AResult.RelStdDevPct, 1) + '%'
  else
    Result := Result + 'FAILED: ' + AResult.Error;
end;

function FormatTable(const AResults: TBenchResultArray; AKind: TBenchKind;
  ASort: TBenchSort): string;
const
  GroupW = 12;  // the longest of BenchGroupNames
var
  Idx: TBenchIndexArray;
  i, NameW, Rank: Integer;
  R: TBenchResult;
  Line, Speed: string;
  X: Double;
begin
  Idx := SortedIndices(AResults, AKind, ASort);
  if Length(Idx) = 0 then
    Exit('');
  NameW := Length('Generator');
  for i := 0 to High(Idx) do
    if Length(AResults[Idx[i]].DisplayName) > NameW then
      NameW := Length(AResults[Idx[i]].DisplayName);

  Line := PadL('#', 3) + '  ' + PadR('Year', 4) + '  ' + PadR('Generator', NameW) +
    '  ' + PadR('Group', GroupW) + '  ' + PadL('ns/op', 10) + '  ' + PadL('+/-%', 5) +
    '  ' + PadL('M ops/s', 9);
  if BenchKindBytes[AKind] > 0 then
    Line := Line + '  ' + PadL('MB/s', 9);
  Line := Line + '  ' + PadL('vs RTL', 8);
  Result := BenchKindTitles[AKind] + sLineBreak + Line + sLineBreak +
    StringOfChar('-', Length(Line)) + sLineBreak;

  Rank := 0;
  for i := 0 to High(Idx) do
  begin
    R := AResults[Idx[i]];
    Inc(Rank);
    Line := PadL(IntToStr(Rank), 3) + '  ' + PadR(YearText(R.Year), 4) + '  ' +
      PadR(R.DisplayName, NameW) + '  ' + PadR(BenchGroupNames[R.Group], GroupW) + '  ';
    if R.Ok then
    begin
      X := SpeedupVsReference(AResults, R);
      if X > 0 then
        Speed := FmtRate(X) + 'x'
      else
        Speed := '';
      Line := Line + PadL(FmtFloat(R.NsMedian, 2), 10) + '  ' +
        PadL(FmtFloat(R.RelStdDevPct, 1), 5) + '  ' +
        PadL(FmtRate(R.OpsPerSecond / 1e6), 9);
      if BenchKindBytes[AKind] > 0 then
        Line := Line + '  ' + PadL(FmtRate(R.MBPerSecond), 9);
      Line := Line + '  ' + PadL(Speed, 8);
    end
    else
      Line := Line + 'FAILED: ' + R.Error;
    Result := Result + TrimRight(Line) + sLineBreak;
  end;
end;

function DescribeSettings(const ASettings: TBenchSettings): string;
var
  K: TBenchKind;
  Kinds: string;
begin
  Kinds := '';
  for K := Low(TBenchKind) to High(TBenchKind) do
    if K in ASettings.Kinds then
    begin
      if Kinds <> '' then
        Kinds := Kinds + ',';
      Kinds := Kinds + BenchKindNames[K];
    end;
  Result := Format('%d samples x ~%d ms each, seed %s, kinds %s',
    [ASettings.Samples, ASettings.SampleMs, UIntToStr(ASettings.Seed), Kinds]);
end;

{ CSV }

function CsvField(const S: string): string;
begin
  if (Pos(',', S) > 0) or (Pos('"', S) > 0) or (Pos(#10, S) > 0) then
    Result := '"' + StringReplace(S, '"', '""', [rfReplaceAll]) + '"'
  else
    Result := S;
end;

function ResultsToCSV(const AResults: TBenchResultArray): string;
var
  i: Integer;
  R: TBenchResult;
begin
  Result := 'kind,group,year,name,variant,source,canonical,ns_median,ns_min,' +
    'ns_mean,ns_max,ns_stddev,rel_stddev_pct,mops_per_s,mb_per_s,vs_rtl,' +
    'ops_per_sample,samples,error' + sLineBreak;
  for i := 0 to High(AResults) do
  begin
    R := AResults[i];
    Result := Result +
      BenchKindNames[R.Kind] + ',' +
      CsvField(BenchGroupNames[R.Group]) + ',' +
      YearText(R.Year) + ',' +
      CsvField(R.Name) + ',' +
      CsvField(R.Variant) + ',' +
      CsvField(R.Source) + ',' +
      JsonBool(R.Canonical) + ',';
    Result := Result +
      FmtFloat(R.NsMedian, 4) + ',' +
      FmtFloat(R.NsMin, 4) + ',' +
      FmtFloat(R.NsMean, 4) + ',' +
      FmtFloat(R.NsMax, 4) + ',' +
      FmtFloat(R.NsStdDev, 4) + ',' +
      FmtFloat(R.RelStdDevPct, 2) + ',' +
      FmtFloat(R.OpsPerSecond / 1e6, 3) + ',' +
      FmtFloat(R.MBPerSecond, 3) + ',' +
      FmtFloat(SpeedupVsReference(AResults, R), 3) + ',' +
      IntToStr(R.OpsPerSample) + ',' +
      IntToStr(R.Samples) + ',' +
      CsvField(R.Error) + sLineBreak;
  end;
end;

{ JSON }

function JsonStr(const S: string): string;
var
  i: Integer;
  C: Char;
begin
  Result := '"';
  for i := 1 to Length(S) do
  begin
{$IFDEF OXYGENE}
    C := S[i - 1];   // Oxygene strings are 0-based
{$ELSE}
    C := S[i];
{$ENDIF}
    case C of
      '"':  Result := Result + '\"';
      '\':  Result := Result + '\\';
      #8:   Result := Result + '\b';
      #9:   Result := Result + '\t';
      #10:  Result := Result + '\n';
      #12:  Result := Result + '\f';
      #13:  Result := Result + '\r';
    else
      if Ord(C) < 32 then
        Result := Result + '\u' + IntToHex(Ord(C), 4)
      else
        Result := Result + C;
    end;
  end;
  Result := Result + '"';
end;

function JsonNum(AValue: Double; ADecimals: Integer): string;
begin
  Result := FmtFloat(AValue, ADecimals);
end;

function ResultsToJSON(const AResults: TBenchResultArray;
  const AEnv: TBenchEnvironment; const ASettings: TBenchSettings): string;
const
  NL = sLineBreak;
var
  i: Integer;
  K: TBenchKind;
  R: TBenchResult;
  Kinds: string;
begin
  Kinds := '';
  for K := Low(TBenchKind) to High(TBenchKind) do
    if K in ASettings.Kinds then
    begin
      if Kinds <> '' then
        Kinds := Kinds + ', ';
      Kinds := Kinds + JsonStr(BenchKindNames[K]);
    end;

  // In several statements: one expression this long (about 90 operators) overflows
  // the Elements compiler's stack (src/oxygene/oxygene.md, 2.8).
  Result := '{' + NL +
    '  "environment": {' + NL +
    '    "compiler": ' + JsonStr(AEnv.Compiler) + ',' + NL +
    '    "target": ' + JsonStr(AEnv.Target) + ',' + NL +
    '    "os": ' + JsonStr(AEnv.OSVersion) + ',' + NL +
    '    "cpu": ' + JsonStr(AEnv.CPU.Brand) + ',' + NL +
    '    "cpu_architecture": ' + JsonStr(AEnv.CPU.ArchitectureName) + ',' + NL;
  Result := Result +
    '    "cpu_vendor": ' + JsonStr(AEnv.CPU.Vendor) + ',' + NL +
    '    "cpu_family": ' + IntToStr(AEnv.CPU.Family) + ',' + NL +
    '    "cpu_model": ' + IntToStr(AEnv.CPU.Model) + ',' + NL +
    '    "cpu_stepping": ' + IntToStr(AEnv.CPU.Stepping) + ',' + NL +
    '    "cpu_features": ' + JsonStr(AEnv.CPU.FeatureList) + ',' + NL +
    '    "cpu_count": ' + IntToStr(AEnv.CPU.LogicalProcessors) + ',' + NL;
  Result := Result +
    '    "pointer_bits": ' + IntToStr(AEnv.PointerBits) + ',' + NL +
    '    "optimization": ' + JsonStr(AEnv.Optimization) + ',' + NL +
    '    "timer_hz": ' + IntToStr(AEnv.TimerFrequency) + ',' + NL +
    '    "pcg_pascal": ' + JsonBool(AEnv.PCGPascal) + NL;
  Result := Result +
    '  },' + NL +
    '  "settings": {' + NL +
    '    "sample_ms": ' + IntToStr(ASettings.SampleMs) + ',' + NL +
    '    "samples": ' + IntToStr(ASettings.Samples) + ',' + NL +
    '    "seed": ' + UIntToStr(ASettings.Seed) + ',' + NL +
    '    "kinds": [' + Kinds + ']' + NL +
    '  },' + NL +
    '  "results": [' + NL;
  for i := 0 to High(AResults) do
  begin
    R := AResults[i];
    Result := Result + '    {' +
      '"kind": ' + JsonStr(BenchKindNames[R.Kind]) +
      ', "group": ' + JsonStr(BenchGroupNames[R.Group]) +
      ', "year": ' + IntToStr(R.Year) +
      ', "name": ' + JsonStr(R.Name) +
      ', "variant": ' + JsonStr(R.Variant) +
      ', "source": ' + JsonStr(R.Source) +
      ', "canonical": ' + JsonBool(R.Canonical);
    if R.Ok then
      Result := Result +
        ', "ns_median": ' + JsonNum(R.NsMedian, 4) +
        ', "ns_min": ' + JsonNum(R.NsMin, 4) +
        ', "ns_mean": ' + JsonNum(R.NsMean, 4) +
        ', "ns_max": ' + JsonNum(R.NsMax, 4) +
        ', "ns_stddev": ' + JsonNum(R.NsStdDev, 4) +
        ', "mops_per_s": ' + JsonNum(R.OpsPerSecond / 1e6, 3) +
        ', "mb_per_s": ' + JsonNum(R.MBPerSecond, 3) +
        ', "vs_rtl": ' + JsonNum(SpeedupVsReference(AResults, R), 3) +
        ', "ops_per_sample": ' + IntToStr(R.OpsPerSample) +
        ', "samples": ' + IntToStr(R.Samples)
    else
      Result := Result + ', "error": ' + JsonStr(R.Error);
    Result := Result + '}';
    if i < High(AResults) then
      Result := Result + ',';
    Result := Result + NL;
  end;
  Result := Result + '  ]' + NL + '}' + NL;
end;

{ Markdown }

function MdCell(const S: string): string;
begin
  Result := StringReplace(S, '|', '\|', [rfReplaceAll]);
end;

function ResultsToMarkdown(const AResults: TBenchResultArray;
  const AEnv: TBenchEnvironment; const ASettings: TBenchSettings;
  ASort: TBenchSort): string;
const
  NL = sLineBreak;
var
  K: TBenchKind;
  Idx: TBenchIndexArray;
  i: Integer;
  R: TBenchResult;
  X: Double;
  Speed: string;
begin
  Result := '# PRNG benchmark' + NL + NL +
    '- ' + AEnv.Compiler + ', ' + AEnv.Target +
    Format(' (%d-bit), optimization %s', [AEnv.PointerBits,
      AEnv.Optimization]) + NL;
  if AEnv.OSVersion <> '' then
    Result := Result + '- ' + AEnv.OSVersion + NL;
  Result := Result + '- CPU: ' + AEnv.CPU.Summary + NL;
  if AEnv.CPU.Features <> [] then
    Result := Result + '- CPU features: ' + AEnv.CPU.FeatureList + NL;
  Result := Result + '- ' + DescribeSettings(ASettings) + NL;
  if AEnv.Optimization = 'off' then
    Result := Result + NL + '> **Warning:** built without optimization; ' +
      'figures are not representative.' + NL;

  for K := Low(TBenchKind) to High(TBenchKind) do
  begin
    Idx := SortedIndices(AResults, K, ASort);
    if Length(Idx) = 0 then
      Continue;
    Result := Result + NL + '## ' + BenchKindTitles[K] + NL + NL +
      '| # | Year | Generator | Group | ns/op | +/-% | M ops/s |';
    if BenchKindBytes[K] > 0 then
      Result := Result + ' MB/s |';
    Result := Result + ' vs RTL | Note |' + NL + '|--:|--:|---|---|--:|--:|--:|';
    if BenchKindBytes[K] > 0 then
      Result := Result + '--:|';
    Result := Result + '--:|---|' + NL;
    for i := 0 to High(Idx) do
    begin
      R := AResults[Idx[i]];
      Result := Result + '| ' + IntToStr(i + 1) + ' | ' + YearText(R.Year) + ' | ' +
        MdCell(R.DisplayName) + ' | ' + BenchGroupNames[R.Group] + ' | ';
      if R.Ok then
      begin
        X := SpeedupVsReference(AResults, R);
        if X > 0 then
          Speed := FmtRate(X) + 'x'
        else
          Speed := '';
        Result := Result + FmtFloat(R.NsMedian, 2) + ' | ' +
          FmtFloat(R.RelStdDevPct, 1) + ' | ' + FmtRate(R.OpsPerSecond / 1e6) + ' | ';
        if BenchKindBytes[K] > 0 then
          Result := Result + FmtRate(R.MBPerSecond) + ' | ';
        Result := Result + Speed + ' | ' + MdCell(R.Note) + ' |' + NL;
      end
      else
      begin
        Result := Result + ' |  |  | ';
        if BenchKindBytes[K] > 0 then
          Result := Result + ' | ';
        Result := Result + ' | FAILED: ' + MdCell(R.Error) + ' |' + NL;
      end;
    end;
  end;

  Result := Result + NL +
    '*ns/op* is the median of the samples; *+/-%* is their relative standard ' +
    'deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` ' +
    'a call is (>1 is faster). *Baseline (counter)* only increments, so its ' +
    'figure is the harness overhead under every Holon.PRNG entry.' + NL;
end;

initialization
{$IFDEF FPC}
  GInvariant := DefaultFormatSettings;
{$ELSE}
  GInvariant := TFormatSettings.Invariant;
{$ENDIF}
  GInvariant.DecimalSeparator := '.';
  GInvariant.ThousandSeparator := ',';

end.
