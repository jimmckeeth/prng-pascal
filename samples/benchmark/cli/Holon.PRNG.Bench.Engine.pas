unit Holon.PRNG.Bench.Engine;

{$I Holon.PRNG.Bench.inc}

// The measuring loop. TBenchRunner walks the enabled subjects of a catalog,
// calibrates an iteration count per measurement so each sample lasts about
// SampleMs, takes Samples timings and reports them through events.
//
// Run is synchronous and touches no UI. A GUI runs it on a worker thread and
// marshals OnProgress/OnResult to the main thread itself (TThread.Queue);
// Cancel may be called from any thread and takes effect within one sample.

interface

uses
  SysUtils, Holon.PRNG.Bench.Subjects;

type
  { TBenchSettings }
  TBenchSettings = record
    SampleMs: Integer;    // target duration of one timed sample
    Samples: Integer;     // timed samples per measurement; the median is reported
    Seed: UInt64;
    Kinds: TBenchKinds;
    class function Default: TBenchSettings; static;
    class function Quick: TBenchSettings; static;
    class function Thorough: TBenchSettings; static;
  end;

  { TBenchResult }
  // One subject x one kind. Descriptive fields are copied out of the subject so
  // a result stays valid after the catalog is gone (saved, sorted, exported).
  TBenchResult = record
    SubjectIndex: Integer;   // index into the catalog it came from
    Year: Integer;
    Name: string;
    Variant: string;
    DisplayName: string;
    Source: string;
    Note: string;
    Group: TBenchGroup;
    Canonical: Boolean;
    Kind: TBenchKind;
    OpsPerSample: Int64;
    Samples: Integer;
    NsMin: Double;           // nanoseconds per operation
    NsMedian: Double;
    NsMean: Double;
    NsMax: Double;
    NsStdDev: Double;
    Fold: UInt64;            // xor-fold of the last sample's outputs
    Error: string;           // non-empty when the measurement raised
    function Ok: Boolean;
    function OpsPerSecond: Double;   // from the median
    function MBPerSecond: Double;    // 0 for kinds that produce no output
    function RelStdDevPct: Double;   // spread between samples, as % of the mean
  end;
  TBenchResultArray = array of TBenchResult;

  TBenchProgressEvent = procedure(Sender: TObject; AStep, ATotal: Integer;
    ASubject: TBenchSubject; AKind: TBenchKind) of object;
  TBenchResultEvent = procedure(Sender: TObject; const AResult: TBenchResult) of object;

  { TBenchRunner }
  TBenchRunner = class
  private
    FCatalog: TBenchCatalog;
    FSettings: TBenchSettings;
    FCancelled: Boolean;
    FSink: UInt64;
    FOnProgress: TBenchProgressEvent;
    FOnResult: TBenchResultEvent;
    function TimeRun(ASubject: TBenchSubject; AKind: TBenchKind;
      ACount: Int64; out AFold: UInt64): Double;
    function Calibrate(ASubject: TBenchSubject; AKind: TBenchKind): Int64;
    procedure Measure(AIndex: Integer; AKind: TBenchKind; var AResult: TBenchResult);
  public
    constructor Create(ACatalog: TBenchCatalog);
    // Number of measurements Run will make with the current selection.
    function MeasurementCount: Integer;
    // Runs every enabled subject for every kind in Settings.Kinds it supports.
    // Returns what was completed; after Cancel that is a partial list.
    function Run: TBenchResultArray;
    procedure Cancel;
    property Catalog: TBenchCatalog read FCatalog;
    property Settings: TBenchSettings read FSettings write FSettings;
    property Cancelled: Boolean read FCancelled;
    // Keeps every fold live, so no optimizer can discard a benchmark loop.
    property Sink: UInt64 read FSink;
    property OnProgress: TBenchProgressEvent read FOnProgress write FOnProgress;
    property OnResult: TBenchResultEvent read FOnResult write FOnResult;
  end;

implementation

uses
  Holon.PRNG.Bench.Platform;

{ TBenchSettings }

class function TBenchSettings.Default: TBenchSettings;
begin
  Result.SampleMs := 100;
  Result.Samples := 5;
  Result.Seed := 12345;
  Result.Kinds := [bkNext32, bkNext64, bkInit];
end;

class function TBenchSettings.Quick: TBenchSettings;
begin
  Result := Default;
  Result.SampleMs := 20;
  Result.Samples := 3;
end;

class function TBenchSettings.Thorough: TBenchSettings;
begin
  Result := Default;
  Result.SampleMs := 250;
  Result.Samples := 9;
end;

{ TBenchResult }

function TBenchResult.Ok: Boolean;
begin
  Result := (Error = '') and (NsMedian > 0);
end;

function TBenchResult.OpsPerSecond: Double;
begin
  if NsMedian > 0 then
    Result := 1e9 / NsMedian
  else
    Result := 0;
end;

function TBenchResult.MBPerSecond: Double;
begin
  Result := OpsPerSecond * BenchKindBytes[Kind] / 1e6;
end;

function TBenchResult.RelStdDevPct: Double;
begin
  if NsMean > 0 then
    Result := 100 * NsStdDev / NsMean
  else
    Result := 0;
end;

{ TBenchRunner }

constructor TBenchRunner.Create(ACatalog: TBenchCatalog);
begin
  inherited Create;
  FCatalog := ACatalog;
  FSettings := TBenchSettings.Default;
end;

procedure TBenchRunner.Cancel;
begin
  FCancelled := True;
end;

function TBenchRunner.MeasurementCount: Integer;
var
  i: Integer;
  K: TBenchKind;
begin
  Result := 0;
  for i := 0 to FCatalog.Count - 1 do
    if FCatalog[i].Enabled then
      for K := Low(TBenchKind) to High(TBenchKind) do
        if (K in FSettings.Kinds) and FCatalog[i].Supports(K) then
          Inc(Result);
end;

function TBenchRunner.TimeRun(ASubject: TBenchSubject; AKind: TBenchKind;
  ACount: Int64; out AFold: UInt64): Double;
var
  T0, T1: Int64;
begin
  T0 := TBenchClock.Ticks;
  AFold := ASubject.Run(AKind, ACount, FSettings.Seed);
  T1 := TBenchClock.Ticks;
  FSink := FSink xor AFold;
  Result := TBenchClock.TicksToSeconds(T1 - T0);
end;

function TBenchRunner.Calibrate(ASubject: TBenchSubject; AKind: TBenchKind): Int64;
const
  MaxCount = Int64(1) shl 40;
var
  Target, T, Factor: Double;
  N: Int64;
  Fold: UInt64;
begin
  // Grow N until one run takes a quarter of the target, then scale to the
  // target. This doubles as the warm-up: caches, branch predictors and the
  // memory manager have all seen the loop before the first timed sample.
  Target := FSettings.SampleMs / 1000;
  if Target <= 0 then
    Target := 0.001;
  N := 1;
  repeat
    T := TimeRun(ASubject, AKind, N, Fold);
    if (T >= Target / 4) or (N >= MaxCount) or FCancelled then
      Break;
    if T <= 0 then
      Factor := 100
    else
    begin
      Factor := (Target / 2) / T;
      if Factor < 2 then
        Factor := 2
      else if Factor > 100 then
        Factor := 100;
    end;
    N := Round(N * Factor);
  until False;
  if T > 0 then
    N := Round(N * (Target / T));
  if N < 1 then
    N := 1;
  Result := N;
end;

procedure SortDoubles(var A: array of Double);
var
  i, j: Integer;
  V: Double;
begin
  for i := 1 to High(A) do
  begin
    V := A[i];
    j := i - 1;
    while (j >= 0) and (A[j] > V) do
    begin
      A[j + 1] := A[j];
      Dec(j);
    end;
    A[j + 1] := V;
  end;
end;

procedure TBenchRunner.Measure(AIndex: Integer; AKind: TBenchKind;
  var AResult: TBenchResult);
var
  S: TBenchSubject;
  N: Int64;
  Times: array of Double;
  i, Count: Integer;
  Sum, SumSq, Mean: Double;
  Fold: UInt64;
begin
  S := FCatalog[AIndex];
  AResult.SubjectIndex := AIndex;
  AResult.Year := S.Year;
  AResult.Name := S.Name;
  AResult.Variant := S.Variant;
  AResult.DisplayName := S.DisplayName;
  AResult.Source := S.Source;
  AResult.Note := S.Note;
  AResult.Group := S.Group;
  AResult.Canonical := S.Canonical;
  AResult.Kind := AKind;
  AResult.OpsPerSample := 0;
  AResult.Samples := 0;
  AResult.NsMin := 0;
  AResult.NsMedian := 0;
  AResult.NsMean := 0;
  AResult.NsMax := 0;
  AResult.NsStdDev := 0;
  AResult.Fold := 0;
  AResult.Error := '';
  try
    N := Calibrate(S, AKind);
    Count := FSettings.Samples;
    if Count < 1 then
      Count := 1;
    SetLength(Times, Count);
    Fold := 0;
    i := 0;
    while (i < Count) and not FCancelled do
    begin
      Times[i] := TimeRun(S, AKind, N, Fold) * 1e9 / N;
      Inc(i);
    end;
    if i = 0 then
      raise Exception.Create('cancelled');
    SetLength(Times, i);
    Count := i;
    SortDoubles(Times);

    Sum := 0;
    for i := 0 to Count - 1 do
      Sum := Sum + Times[i];
    Mean := Sum / Count;
    SumSq := 0;
    for i := 0 to Count - 1 do
      SumSq := SumSq + Sqr(Times[i] - Mean);

    AResult.OpsPerSample := N;
    AResult.Samples := Count;
    AResult.NsMin := Times[0];
    AResult.NsMax := Times[Count - 1];
    if Odd(Count) then
      AResult.NsMedian := Times[Count div 2]
    else
      AResult.NsMedian := (Times[Count div 2 - 1] + Times[Count div 2]) / 2;
    AResult.NsMean := Mean;
    if Count > 1 then
      AResult.NsStdDev := Sqrt(SumSq / (Count - 1));
    AResult.Fold := Fold;
  except
    on E: Exception do
      AResult.Error := E.ClassName + ': ' + E.Message;
  end;
end;

function TBenchRunner.Run: TBenchResultArray;
var
  i, Step, Total, Found: Integer;
  K: TBenchKind;
  S: TBenchSubject;
  R: TBenchResult;
begin
  FCancelled := False;
  Total := MeasurementCount;
  SetLength(Result, Total);
  Found := 0;
  Step := 0;
  for i := 0 to FCatalog.Count - 1 do
  begin
    S := FCatalog[i];
    if not S.Enabled then
      Continue;
    // Prepare once per subject; the Next kinds draw from the same instance,
    // and Init (last in the enum) builds its own.
    try
      S.Prepare(FSettings.Seed);
    except
      on E: Exception do
      begin
        // Report the failure against every kind it would have run.
        for K := Low(TBenchKind) to High(TBenchKind) do
          if (K in FSettings.Kinds) and S.Supports(K) then
          begin
            Inc(Step);
            R := Default(TBenchResult);
            R.SubjectIndex := i;
            R.Year := S.Year;
            R.Name := S.Name;
            R.Variant := S.Variant;
            R.DisplayName := S.DisplayName;
            R.Source := S.Source;
            R.Note := S.Note;
            R.Group := S.Group;
            R.Canonical := S.Canonical;
            R.Kind := K;
            R.Error := E.ClassName + ': ' + E.Message;
            Result[Found] := R;
            Inc(Found);
            if Assigned(FOnProgress) then
              FOnProgress(Self, Step, Total, S, K);
            if Assigned(FOnResult) then
              FOnResult(Self, R);
          end;
        Continue;
      end;
    end;
    try
      for K := Low(TBenchKind) to High(TBenchKind) do
      begin
        if FCancelled then
          Break;
        if not ((K in FSettings.Kinds) and S.Supports(K)) then
          Continue;
        Inc(Step);
        if Assigned(FOnProgress) then
          FOnProgress(Self, Step, Total, S, K);
        Measure(i, K, R);
        if FCancelled and not R.Ok then
          Break;
        Result[Found] := R;
        Inc(Found);
        if Assigned(FOnResult) then
          FOnResult(Self, R);
      end;
    finally
      S.Release;
    end;
    if FCancelled then
      Break;
  end;
  SetLength(Result, Found);
end;

end.
