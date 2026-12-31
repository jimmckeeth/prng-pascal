// Oxygene (Elements Island) shim for samples/benchmark/cli/Holon.PRNG.Bench.Platform.pas:
// the clock and the environment description, over the Elements RTL.
unit Holon.PRNG.Bench.Platform;

interface

uses
  Holon.CPUInfo;

type
  TBenchClock = public record
    class function Ticks: Int64;
    class function Frequency: Int64;
    class function TicksToSeconds(ATicks: Int64): Double;
  end;

  TBenchEnvironment = public record
    Compiler: string;
    Target: string;
    OSVersion: string;
    CPU: TCPUInfo;
    PointerBits: Integer;
    Optimization: string;
    TimerFrequency: Int64;
    PCGPascal: Boolean;
    function Summary: string;
  end;

function GetBenchEnvironment: TBenchEnvironment;

implementation

uses
  SysUtils;

class function TBenchClock.Ticks: Int64;
begin
  // 100 ns ticks; every sample runs for tens of milliseconds, so ample.
  Result := DateTime.UtcNow.Ticks;
end;

class function TBenchClock.Frequency: Int64;
begin
  Result := 10000000;
end;

class function TBenchClock.TicksToSeconds(ATicks: Int64): Double;
begin
  Result := ATicks / Frequency;
end;

function GetBenchEnvironment: TBenchEnvironment;
begin
  Result.Compiler := 'Oxygene (Elements Island, ebuild)';
  {$IF LINUX}
  var lOS := 'linux';
  {$ELSE}
  var lOS := 'windows';
  {$ENDIF}
  if sizeOf(IntPtr) = 8 then
    Result.Target := 'x86_64-' + lOS
  else
    Result.Target := 'i386-' + lOS;
  Result.OSVersion := '';
  Result.CPU := GetCPUInfo;
  Result.PointerBits := sizeOf(IntPtr) * 8;
  Result.Optimization := 'on';
  Result.TimerFrequency := TBenchClock.Frequency;
  Result.PCGPascal := False;
end;

function TBenchEnvironment.Summary: string;
begin
  Result := Compiler + ', ' + Target + Format(' (%d-bit)', [PointerBits]) +
    ', optimization ' + Optimization;
  Result := Result + sLineBreak + 'CPU: ' + CPU.Summary;
  Result := Result + sLineBreak + Format('Timer frequency %d Hz; pcg-pascal off', [TimerFrequency]);
end;

end.
