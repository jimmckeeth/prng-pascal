unit Holon.CPUInfo;

// Cross-platform description of the CPU a program is running on: vendor,
// brand string, family/model/stepping, logical processor count and the
// instruction-set extensions that matter to number-crunching code.
//
// Self-contained on purpose -- no project include file, no dependencies
// beyond the RTL -- so the same file can be dropped into any Holon project
// (prng-pascal's benchmark, DelphiCSPRNG's benchmark) and compile unchanged
// under Free Pascal and Delphi.
//
// Where the information comes from:
//   x86 / x86-64  CPUID, on every OS. Delphi provides System.GetCPUID; FPC
//                 has no equivalent, so this unit issues CPUID itself.
//   other CPUs    the OS: the registry on Windows, /proc/cpuinfo on Linux
//                 and Android. No feature flags are reported there.
//
// Feature flags are what the CPU advertises. AVX, AVX2 and AVX-512 also need
// the OS to save the wider registers on a context switch, which is reported
// separately as OSAVXEnabled / OSAVX512Enabled (CPUID OSXSAVE + XGETBV).
// Delphi's LLVM-based compilers (Linux, macOS) have no inline assembler, so
// there XGETBV is skipped and both are inferred from OSXSAVE alone.

{$IFDEF FPC}
  {$MODE DELPHI}
  {$ASMMODE INTEL}
{$ENDIF}
{$Q-}{$R-}

// One spelling of the target CPU for both compilers: FPC and Delphi name
// them differently (CPUX86_64 vs CPUX64, CPUI386 vs CPUX86, CPUAARCH64 vs
// CPUARM64).
{$IF Defined(CPUX64) or Defined(CPUX86_64) or Defined(CPUAMD64)}
  {$DEFINE HOLON_CPU_X64}
{$ELSEIF Defined(CPUX86) or Defined(CPUI386) or Defined(CPU386)}
  {$DEFINE HOLON_CPU_X86}
{$ELSEIF Defined(CPUARM64) or Defined(CPUAARCH64)}
  {$DEFINE HOLON_CPU_ARM64}
{$ELSEIF Defined(CPUARM)}
  {$DEFINE HOLON_CPU_ARM}
{$IFEND}
{$IF Defined(HOLON_CPU_X64) or Defined(HOLON_CPU_X86)}
  {$DEFINE HOLON_HAS_CPUID}
{$IFEND}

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
{$IFDEF FPC}
  {$IFDEF MSWINDOWS}
  Windows, Registry,
  {$ENDIF}
  SysUtils, Classes;
{$ELSE}
  {$IFDEF MSWINDOWS}
  Winapi.Windows, System.Win.Registry,
  {$ENDIF}
  System.SysUtils, System.Classes;
{$ENDIF}

{ CPUID / XGETBV }

{$IFDEF HOLON_HAS_CPUID}
  {$IFDEF FPC}
// FPC ships no CPUID wrapper. Locals are addressed by name in the asm block,
// and the clobber list tells the compiler which registers CPUID trashes, so
// it saves EBX/RBX itself.
function CPUID(ALeaf: UInt32; ASubLeaf: UInt32): TCPUIDRegs;
var
  A, B, C, D: UInt32;
begin
  asm
    mov eax, ALeaf
    mov ecx, ASubLeaf
    cpuid
    mov A, eax
    mov B, ebx
    mov C, ecx
    mov D, edx
  {$IFDEF HOLON_CPU_X64}
  end ['rax', 'rbx', 'rcx', 'rdx'];
  {$ELSE}
  end ['eax', 'ebx', 'ecx', 'edx'];
  {$ENDIF}
  Result.EAX := A;
  Result.EBX := B;
  Result.ECX := C;
  Result.EDX := D;
end;

// XCR0, the mask of register states the OS saves. Only call when CPUID
// reports OSXSAVE, or it raises #UD.
function ReadXCR0: UInt64;
var
  Lo, Hi: UInt32;
begin
  asm
    xor ecx, ecx
    db $0F, $01, $D0      // xgetbv, spelled out for older assemblers
    mov Lo, eax
    mov Hi, edx
  {$IFDEF HOLON_CPU_X64}
  end ['rax', 'rcx', 'rdx'];
  {$ELSE}
  end ['eax', 'ecx', 'edx'];
  {$ENDIF}
  Result := (UInt64(Hi) shl 32) or Lo;
end;
  {$ELSE}
{$WARN SYMBOL_PLATFORM OFF} // GetCPUID exists only on x86/x64, which is all this branch compiles for
function CPUID(ALeaf: UInt32; ASubLeaf: UInt32): TCPUIDRegs;
var
  R: TCPUIDRec;
begin
  R := GetCPUID(ALeaf, ASubLeaf);
  Result.EAX := R.EAX;
  Result.EBX := R.EBX;
  Result.ECX := R.ECX;
  Result.EDX := R.EDX;
end;
{$WARN SYMBOL_PLATFORM ON}

    {$IF not Defined(MSWINDOWS)}
// Delphi's non-Windows compilers are LLVM-based and accept no inline
// assembler, so XCR0 cannot be read there. OSXSAVE being set already means
// the OS manages extended state, and every kernel that does so enables at
// least SSE+AVX; report that, and AVX-512 as enabled when the CPU has it.
function ReadXCR0: UInt64;
begin
  Result := $E6;
end;
    {$ELSEIF Defined(HOLON_CPU_X64)}
function ReadXCR0: UInt64;
asm
  // Win64 returns in RAX; RCX/RDX are volatile.
  xor ecx, ecx
  db $0F, $01, $D0        // xgetbv
  shl rdx, 32
  or  rax, rdx
end;
    {$ELSE}
function ReadXCR0: UInt64;
asm
  // Win32 register convention returns a UInt64 in EDX:EAX, as xgetbv leaves it.
  xor ecx, ecx
  db $0F, $01, $D0        // xgetbv
end;
    {$IFEND}
  {$ENDIF}
{$ELSE}
function CPUID(ALeaf: UInt32; ASubLeaf: UInt32): TCPUIDRegs;
begin
  Result.EAX := 0;
  Result.EBX := 0;
  Result.ECX := 0;
  Result.EDX := 0;
end;
{$ENDIF}

{ OS fallbacks for the brand string }

function OSProcessorName: string;
{$IF Defined(MSWINDOWS)}
var
  Reg: TRegistry;
begin
  Result := '';
  try
    Reg := TRegistry.Create(KEY_READ);
    try
      Reg.RootKey := HKEY_LOCAL_MACHINE;
      if Reg.OpenKeyReadOnly('HARDWARE\DESCRIPTION\System\CentralProcessor\0') and
         Reg.ValueExists('ProcessorNameString') then
        Result := Trim(Reg.ReadString('ProcessorNameString'));
    finally
      Reg.Free;
    end;
  except
    Result := '';
  end;
end;
{$ELSEIF Defined(LINUX) or Defined(ANDROID)}
const
  // x86 kernels say 'model name'; ARM kernels vary between these.
  Keys: array[0..3] of string = ('model name', 'Model', 'Hardware', 'Processor');
var
  Lines: TStringList;
  i, k, P: Integer;
  S: string;
begin
  Result := '';
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile('/proc/cpuinfo');
    except
      Exit;
    end;
    for k := Low(Keys) to High(Keys) do
      for i := 0 to Lines.Count - 1 do
      begin
        S := Lines[i];
        P := Pos(':', S);
        if (P > 0) and SameText(Trim(Copy(S, 1, P - 1)), Keys[k]) then
        begin
          Result := Trim(Copy(S, P + 1, MaxInt));
          if Result <> '' then
            Exit;
        end;
      end;
  finally
    Lines.Free;
  end;
end;
{$ELSE}
begin
  Result := '';
end;
{$IFEND}

{ Building the description }

function RegsToText(const ARegs: array of UInt32): string;
var
  i, b: Integer;
  V: UInt32;
begin
  // Vendor and brand strings are ASCII packed four bytes per register,
  // least significant byte first, NUL-padded.
  Result := '';
  for i := 0 to High(ARegs) do
  begin
    V := ARegs[i];
    for b := 0 to 3 do
    begin
      if (V and $FF) <> 0 then
        Result := Result + Char(V and $FF);
      V := V shr 8;
    end;
  end;
end;

function CollapseSpaces(const S: string): string;
var
  i: Integer;
begin
  // Intel pads brand strings with runs of spaces.
  Result := '';
  for i := 1 to Length(S) do
    if not ((S[i] = ' ') and (Result <> '') and (Result[Length(Result)] = ' ')) then
      Result := Result + S[i];
  Result := Trim(Result);
end;

function Bit(AValue: UInt32; AIndex: Integer): Boolean; inline;
begin
  Result := (AValue and (UInt32(1) shl AIndex)) <> 0;
end;

procedure DescribeX86(var AInfo: TCPUInfo);
{$IFDEF HOLON_HAS_CPUID}
var
  L0, L1, L7, LExt, R: TCPUIDRegs;
  MaxExt, Leaf: UInt32;
  Brand: string;
  XCR0: UInt64;
begin
  AInfo.HasCPUID := True;
  L0 := CPUID(0);
  AInfo.Vendor := RegsToText([L0.EBX, L0.EDX, L0.ECX]);

  L1 := CPUID(1);
  AInfo.Stepping := L1.EAX and $F;
  AInfo.Model := (L1.EAX shr 4) and $F;
  AInfo.Family := (L1.EAX shr 8) and $F;
  // Intel and AMD both fold the extended model in for family 6 and 15.
  if (AInfo.Family = 6) or (AInfo.Family = 15) then
    AInfo.Model := AInfo.Model or Integer(((L1.EAX shr 16) and $F) shl 4);
  if AInfo.Family = 15 then
    Inc(AInfo.Family, (L1.EAX shr 20) and $FF);

  if L0.EAX >= 7 then
    L7 := CPUID(7, 0)
  else
    FillChar(L7, SizeOf(L7), 0);

  if Bit(L1.EDX, 26) then Include(AInfo.Features, cfSSE2);
  if Bit(L1.ECX, 0)  then Include(AInfo.Features, cfSSE3);
  if Bit(L1.ECX, 1)  then Include(AInfo.Features, cfPCLMUL);
  if Bit(L1.ECX, 9)  then Include(AInfo.Features, cfSSSE3);
  if Bit(L1.ECX, 12) then Include(AInfo.Features, cfFMA);
  if Bit(L1.ECX, 19) then Include(AInfo.Features, cfSSE41);
  if Bit(L1.ECX, 20) then Include(AInfo.Features, cfSSE42);
  if Bit(L1.ECX, 23) then Include(AInfo.Features, cfPOPCNT);
  if Bit(L1.ECX, 25) then Include(AInfo.Features, cfAESNI);
  if Bit(L1.ECX, 28) then Include(AInfo.Features, cfAVX);
  if Bit(L1.ECX, 29) then Include(AInfo.Features, cfF16C);
  if Bit(L1.ECX, 30) then Include(AInfo.Features, cfRDRAND);
  if Bit(L7.EBX, 3)  then Include(AInfo.Features, cfBMI1);
  if Bit(L7.EBX, 5)  then Include(AInfo.Features, cfAVX2);
  if Bit(L7.EBX, 8)  then Include(AInfo.Features, cfBMI2);
  if Bit(L7.EBX, 16) then Include(AInfo.Features, cfAVX512F);
  if Bit(L7.EBX, 18) then Include(AInfo.Features, cfRDSEED);
  if Bit(L7.EBX, 19) then Include(AInfo.Features, cfADX);
  if Bit(L7.EBX, 29) then Include(AInfo.Features, cfSHA);

  // OSXSAVE (leaf 1 ECX bit 27) says XGETBV is usable; XCR0 then says which
  // register files the OS preserves: bits 1-2 SSE+AVX, bits 5-7 AVX-512.
  if Bit(L1.ECX, 27) then
  begin
    XCR0 := ReadXCR0;
    AInfo.OSAVXEnabled := (XCR0 and $6) = $6;
    AInfo.OSAVX512Enabled := AInfo.OSAVXEnabled and ((XCR0 and $E0) = $E0);
  end;

  MaxExt := CPUID($80000000).EAX;
  if MaxExt >= $80000001 then
  begin
    LExt := CPUID($80000001);
    if Bit(LExt.EDX, 29) then Include(AInfo.Features, cfX64);
  end;
  Brand := '';
  if MaxExt >= $80000004 then
    for Leaf := $80000002 to $80000004 do
    begin
      R := CPUID(Leaf);
      Brand := Brand + RegsToText([R.EAX, R.EBX, R.ECX, R.EDX]);
    end;
  AInfo.Brand := CollapseSpaces(Brand);
end;
{$ELSE}
begin
end;
{$ENDIF}

function BuildCPUInfo: TCPUInfo;
begin
  Result := Default(TCPUInfo);
{$IF Defined(HOLON_CPU_X64)}
  Result.Architecture := caX64;
{$ELSEIF Defined(HOLON_CPU_X86)}
  Result.Architecture := caX86;
{$ELSEIF Defined(HOLON_CPU_ARM64)}
  Result.Architecture := caARM64;
{$ELSEIF Defined(HOLON_CPU_ARM)}
  Result.Architecture := caARM;
{$ELSE}
  Result.Architecture := caUnknown;
{$IFEND}
  Result.LogicalProcessors := TThread.ProcessorCount;
  DescribeX86(Result);
  if Result.Brand = '' then
    Result.Brand := OSProcessorName;
end;

var
  GCached: Boolean = False;
  GInfo: TCPUInfo;

function GetCPUInfo: TCPUInfo;
begin
  // A race between two first callers only builds the same value twice.
  if not GCached then
  begin
    GInfo := BuildCPUInfo;
    GCached := True;
  end;
  Result := GInfo;
end;

{ TCPUInfo }

function TCPUInfo.Has(AFeature: TCPUFeature): Boolean;
begin
  Result := AFeature in Features;
end;

function TCPUInfo.ArchitectureName: string;
begin
  Result := CPUArchitectureNames[Architecture];
end;

function TCPUInfo.FeatureList(const ASeparator: string): string;
var
  F: TCPUFeature;
begin
  Result := '';
  for F := Low(TCPUFeature) to High(TCPUFeature) do
    if F in Features then
    begin
      if Result <> '' then
        Result := Result + ASeparator;
      Result := Result + CPUFeatureNames[F];
    end;
end;

function TCPUInfo.Signature: string;
begin
  if HasCPUID then
    Result := Format('%s, family %d model %d stepping %d',
      [Vendor, Family, Model, Stepping])
  else
    Result := '';
end;

function TCPUInfo.Summary: string;
begin
  if Brand <> '' then
    Result := Brand
  else
    Result := ArchitectureName + ' CPU';
  if HasCPUID then
    Result := Result + ' (' + Signature + ')';
  Result := Result + Format(', %d logical processors', [LogicalProcessors]);
end;

end.
