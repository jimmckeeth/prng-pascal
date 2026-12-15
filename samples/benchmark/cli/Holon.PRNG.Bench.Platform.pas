unit Holon.PRNG.Bench.Platform;

{$I Holon.PRNG.Bench.inc}

// The only platform-specific code in the benchmark: a monotonic high-resolution
// clock and a description of the machine and build being measured. Everything
// above this unit is portable, which is what lets the console and FireMonkey
// front ends share it unchanged.

interface

uses
  Holon.CPUInfo;

type
  { TBenchClock }
  // A monotonic tick counter. Delphi uses TStopwatch on every platform; FPC has
  // no TStopwatch in 3.2, so it reads QueryPerformanceCounter on Windows and
  // clock_gettime(CLOCK_MONOTONIC) on Unix.
  TBenchClock = record
    class function Ticks: Int64; static;
    class function Frequency: Int64; static;
    class function TicksToSeconds(ATicks: Int64): Double; static;
  end;

  { TBenchEnvironment }
  // What was measured on, for the report header. Benchmark numbers without the
  // compiler, target and optimization state next to them are not comparable.
  TBenchEnvironment = record
    Compiler: string;      // e.g. 'Free Pascal 3.2.2' or 'Delphi 37.0'
    Target: string;        // e.g. 'x86_64-win64'
    OSVersion: string;     // best effort; empty where the RTL cannot say
    CPU: TCPUInfo;         // vendor, brand, signature, feature flags
    PointerBits: Integer;
    // 'on' or 'off' under Delphi ($O). FPC sets no symbol or switch for its -O
    // level, so there it is 'unknown' and the build command is the record.
    Optimization: string;
    TimerFrequency: Int64;
    PCGPascal: Boolean;    // whether BENCH_PCG_PASCAL was defined
    function Summary: string;
  end;

function GetBenchEnvironment: TBenchEnvironment;

implementation

uses
{$IFDEF FPC}
  {$IFDEF MSWINDOWS}
  Windows,
  {$ENDIF}
  {$IFDEF UNIX}
  BaseUnix, Unix, {$IFDEF LINUX}Linux,{$ENDIF}
  {$ENDIF}
  SysUtils, Classes;
{$ELSE}
  {$IFDEF MSWINDOWS}
  Winapi.Windows,
  {$ENDIF}
  System.Diagnostics, System.SysUtils, System.Classes;
{$ENDIF}

{ TBenchClock }

class function TBenchClock.Ticks: Int64;
{$IFDEF FPC}
  {$IFDEF MSWINDOWS}
begin
  QueryPerformanceCounter(Result);
end;
  {$ELSE}
    {$IFDEF LINUX}
var
  TS: TTimeSpec;
begin
  clock_gettime(CLOCK_MONOTONIC, @TS);
  Result := Int64(TS.tv_sec) * 1000000000 + TS.tv_nsec;
end;
    {$ELSE}
var
  TV: TTimeVal;
begin
  // Microsecond resolution only, which is still ample: every sample runs for
  // tens of milliseconds.
  fpgettimeofday(@TV, nil);
  Result := Int64(TV.tv_sec) * 1000000 + TV.tv_usec;
end;
    {$ENDIF}
  {$ENDIF}
{$ELSE}
begin
  Result := TStopwatch.GetTimeStamp;
end;
{$ENDIF}

class function TBenchClock.Frequency: Int64;
{$IFDEF FPC}
  {$IFDEF MSWINDOWS}
begin
  QueryPerformanceFrequency(Result);
end;
  {$ELSE}
begin
  {$IFDEF LINUX}
  Result := 1000000000;
  {$ELSE}
  Result := 1000000;
  {$ENDIF}
end;
  {$ENDIF}
{$ELSE}
begin
  Result := TStopwatch.Frequency;
end;
{$ENDIF}

class function TBenchClock.TicksToSeconds(ATicks: Int64): Double;
begin
  Result := ATicks / Frequency;
end;

{ Environment }

function TargetName: string;
begin
{$IFDEF FPC}
  Result := {$I %FPCTARGETCPU%} + '-' + {$I %FPCTARGETOS%};
{$ELSE}
  {$IF Defined(CPUX64)}
  Result := 'x86_64';
  {$ELSEIF Defined(CPUX86)}
  Result := 'i386';
  {$ELSEIF Defined(CPUARM64)}
  Result := 'aarch64';
  {$ELSEIF Defined(CPUARM)}
  Result := 'arm';
  {$ELSE}
  Result := 'unknown-cpu';
  {$IFEND}
  {$IF Defined(MSWINDOWS)}
  Result := Result + '-windows';
  {$ELSEIF Defined(ANDROID)}
  Result := Result + '-android';
  {$ELSEIF Defined(IOS)}
  Result := Result + '-ios';
  {$ELSEIF Defined(MACOS)}
  Result := Result + '-macos';
  {$ELSEIF Defined(LINUX)}
  Result := Result + '-linux';
  {$ELSE}
  Result := Result + '-unknown-os';
  {$IFEND}
{$ENDIF}
end;

function CompilerName: string;
begin
{$IFDEF FPC}
  Result := 'Free Pascal ' + {$I %FPCVERSION%};
{$ELSE}
  Result := Format('Delphi (CompilerVersion %.1f)', [CompilerVersion],
    TFormatSettings.Invariant);
{$ENDIF}
end;

function GetBenchEnvironment: TBenchEnvironment;
begin
  Result.Compiler := CompilerName;
  Result.Target := TargetName;
{$IFDEF FPC}
  Result.OSVersion := '';
{$ELSE}
  Result.OSVersion := TOSVersion.ToString;
{$ENDIF}
  Result.CPU := GetCPUInfo;
  Result.PointerBits := SizeOf(Pointer) * 8;
{$IFDEF FPC}
  Result.Optimization := 'unknown';
{$ELSE}
  {$IFOPT O+}
  Result.Optimization := 'on';
  {$ELSE}
  Result.Optimization := 'off';
  {$ENDIF}
{$ENDIF}
  Result.TimerFrequency := TBenchClock.Frequency;
{$IFDEF BENCH_PCG_PASCAL}
  Result.PCGPascal := True;
{$ELSE}
  Result.PCGPascal := False;
{$ENDIF}
end;

function TBenchEnvironment.Summary: string;
const
  OnOff: array[Boolean] of string = ('off', 'on');
begin
  Result := Compiler + ', ' + Target + Format(' (%d-bit)', [PointerBits]) +
    ', optimization ' + Optimization;
  if OSVersion <> '' then
    Result := Result + sLineBreak + OSVersion;
  Result := Result + sLineBreak + 'CPU: ' + CPU.Summary;
  if CPU.Features <> [] then
  begin
    Result := Result + sLineBreak + 'CPU features: ' + CPU.FeatureList;
    if CPU.Has(cfAVX) and not CPU.OSAVXEnabled then
      Result := Result + ' (AVX state not enabled by the OS)';
  end;
  Result := Result + sLineBreak + Format('Timer frequency %d Hz; pcg-pascal %s',
    [TimerFrequency, OnOff[PCGPascal]]);
end;

end.
