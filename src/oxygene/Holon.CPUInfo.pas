// Oxygene (Elements Island) shim for samples/benchmark/cli/Holon.CPUInfo.pas.
// Island has no inline assembler in this setup, so there is no CPUID: the
// brand string comes from the OS (/proc/cpuinfo on Linux, PROCESSOR_IDENTIFIER on
// Windows) and no feature flags are reported. Same interface as the original.
unit Holon.CPUInfo;

interface

type
  TCPUArchitecture = (caUnknown, caX86, caX64, caARM, caARM64);

  TCPUFeature = (
    cfX64,        // x86-64 long mode (tells a 32-bit process it is on a 64-bit CPU)
    cfSSE2, cfSSE3, cfSSSE3, cfSSE41, cfSSE42, cfPOPCNT,
    cfAVX, cfAVX2, cfFMA, cfF16C, cfAVX512F,
    cfBMI1, cfBMI2, cfADX,
    cfAESNI, cfPCLMUL, cfSHA,
    cfRDRAND, cfRDSEED);
  TCPUFeatures = set of TCPUFeature;

  TCPUIDRegs = record
    EAX, EBX, ECX, EDX: UInt32;
  end;

  { TCPUInfo }
  TCPUInfo = record
    Architecture: TCPUArchitecture;   // what this binary was compiled for
    HasCPUID: Boolean;
    Vendor: string;                   // 'GenuineIntel', 'AuthenticAMD', ... ('' without CPUID)
    Brand: string;                    // marketing name, e.g. 'AMD Ryzen 5 3600 6-Core Processor'
    Family: Integer;                  // display family/model, extended fields folded in
    Model: Integer;
    Stepping: Integer;
    LogicalProcessors: Integer;
    Features: TCPUFeatures;
    OSAVXEnabled: Boolean;            // OS saves YMM state: AVX/AVX2/FMA usable
    OSAVX512Enabled: Boolean;         // OS saves ZMM/opmask state: AVX-512 usable
    function Has(AFeature: TCPUFeature): Boolean;
    function ArchitectureName: string;
    // Feature names in enum order, e.g. 'SSE2 SSSE3 AVX AVX2 AES-NI'.
    function FeatureList(const ASeparator: string = ' '): string;
    // 'AuthenticAMD, family 23 model 113 stepping 0' ('' without CPUID).
    function Signature: string;
    // Brand (or architecture), signature and processor count on one line.
    function Summary: string;
  end;

const
  CPUFeatureNames: array[TCPUFeature] of string = (
    'x86-64',
    'SSE2', 'SSE3', 'SSSE3', 'SSE4.1', 'SSE4.2', 'POPCNT',
    'AVX', 'AVX2', 'FMA', 'F16C', 'AVX-512F',
    'BMI1', 'BMI2', 'ADX',
    'AES-NI', 'PCLMUL', 'SHA',
    'RDRAND', 'RDSEED');

  CPUArchitectureNames: array[TCPUArchitecture] of string =
    ('unknown', 'x86', 'x86-64', 'ARM', 'ARM64');

// Described once, on first call, then cached; the CPU does not change under
// a running process.
function GetCPUInfo: TCPUInfo;

// Raw CPUID. All zeros on CPUs without CPUID.
function CPUID(ALeaf: UInt32; ASubLeaf: UInt32 = 0): TCPUIDRegs;

implementation

uses
  SysUtils;

function CPUID(ALeaf: UInt32; ASubLeaf: UInt32): TCPUIDRegs;
begin
  Result.EAX := 0; Result.EBX := 0; Result.ECX := 0; Result.EDX := 0;
end;

function OSProcessorName(var ACount: Integer): String;
begin
  Result := '';
  ACount := 0;
  {$IF LINUX}
  try
    // File.ReadText sees /proc files as empty (their reported size is 0), so
    // read the stream directly.
    var lFile := new FileStream('/proc/cpuinfo', FileMode.Open, FileAccess.Read);
    var lBuf := new Byte[262144];
    var lLen := lFile.Read(lBuf, 0, length(lBuf));
    var lText := Encoding.UTF8.GetString(lBuf, 0, lLen);
    for each lLine in lText.Replace(#13, '').Split(#10) do begin
      var lP := lLine.IndexOf(':');
      if lP <= 0 then continue;
      var lKey := lLine.Substring(0, lP).Trim;
      if lKey = 'processor' then inc(ACount)
      else if (lKey = 'model name') and (Result = '') then Result := lLine.Substring(lP + 1).Trim;
    end;
  except
  end;
  {$ELSEIF WINDOWS}
  var lId := RemObjects.Elements.RTL.Environment.EnvironmentVariable['PROCESSOR_IDENTIFIER'];
  if lId <> nil then Result := lId;
  var lN := RemObjects.Elements.RTL.Environment.EnvironmentVariable['NUMBER_OF_PROCESSORS'];
  if lN <> nil then ACount := StrToInt(lN);
  {$ENDIF}
end;

// No caching: a global with an initializer (GCached: Boolean := False) is not
// initialized when the unit's initialization does not run, and the garbage
// value made the cache look filled.
function GetCPUInfo: TCPUInfo;
var
  lCount: Integer;
begin
  Result.Architecture := if sizeOf(IntPtr) = 8 then TCPUArchitecture.caX64 else TCPUArchitecture.caX86;
  Result.HasCPUID := False;
  Result.Vendor := '';
  Result.Brand := OSProcessorName(lCount);
  Result.Family := 0;
  Result.Model := 0;
  Result.Stepping := 0;
  Result.LogicalProcessors := lCount;
  Result.Features := [];
  Result.OSAVXEnabled := False;
  Result.OSAVX512Enabled := False;
end;

function TCPUInfo.Has(AFeature: TCPUFeature): Boolean;
begin
  Result := AFeature in Features;
end;

function TCPUInfo.ArchitectureName: string;
begin
  Result := CPUArchitectureNames[Architecture];
end;

function TCPUInfo.FeatureList(const ASeparator: string): string;
begin
  Result := '';
end;

function TCPUInfo.Signature: string;
begin
  Result := '';
end;

function TCPUInfo.Summary: string;
begin
  if Brand <> '' then Result := Brand else Result := ArchitectureName + ' CPU';
end;

end.
