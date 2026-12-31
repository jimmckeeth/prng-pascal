// Elements (Island) shim: stands in for the slice of Delphi/FPC SysUtils that
// this repo's sources and test harness use, so they compile unchanged. Not part
// of the Delphi/FPC builds -- those never see this folder.
unit SysUtils;

interface

const
  MaxInt = 2147483647;

type
  // Delphi's TInterfacedObject, over Island's InterfacedObject.
  TInterfacedObject = public class(InterfacedObject)
  end;

  // Delphi's TArray<T> is a plain dynamic array.
  TArray<T> = public array of T;

  TThread = public static class
  public
    class function GetTickCount64: UInt64;
  end;

  // Adds Delphi's CreateFmt to the built-in Exception.
  Exception = public class(RemObjects.Elements.System.Exception)
  public
    constructor Create(const AMsg: String);
    constructor CreateFmt(const AFormat: String; const AArgs: array of Object);
  end;

// Delphi's Free and ClassName. Island is garbage-collected, so Free has nothing
// to do; it exists so manual-lifetime call sites compile unchanged.
type
  TObjectHelper = public extension class(Object)
  public
    method Free;
    method ClassName: String;
  end;

function Format(const AFormat: String; const AArgs: array of Object): String;
// Locale settings: only the decimal separator is ever consulted, and the
// shim's StrToFloat always uses '.', so this is a placeholder.
type
  TFormatSettings = public record
  public
    DecimalSeparator: Char;
    ThousandSeparator: Char;
    class function Create: TFormatSettings;
    class function Create(const ALocale: String): TFormatSettings;
    class function Invariant: TFormatSettings;
  end;

// Delphi's Random(ARange): the runtime library's own generator (here the Elements
// RTL's Random class), a value in 0..ARange-1. A class-based RTL, not an interface.
function Random(ARange: Integer): Integer;
function IntToStr(AValue: Int64): String;
function UIntToStr(AValue: UInt64): String;
// Upper-case hex of the value's bits, left-padded with zeros to ADigits.
function IntToHex(AValue: Int64; ADigits: Integer): String;
function StrToInt(const S: String): Integer;
function StrToFloat(const S: String; const AFormat: TFormatSettings): Double;
function Abs(AValue: Double): Double;
function Trim(const S: String): String;
function SameText(const A, B: String): Boolean;
function StrToUInt64(const S: String): UInt64;
// Delphi's 1-based Copy.
function Copy(const S: String; AIndex, ACount: Integer): String;
// FillChar zeroes a block; the ISAAC seeds are the only callers, and Island has
// no untyped var parameters, so the two seed shapes get one overload each.
procedure FillChar(var A: array[0..255] of UInt32; ASize: Integer; AValue: Byte); overload;
procedure FillChar(var A: array[0..255] of UInt64; ASize: Integer; AValue: Byte); overload;
function ExtractFilePath(const AFileName: String): String;
function ParamStr(AIndex: Integer): String;
procedure Halt(ACode: Integer);
// The runner prints several pieces in one Writeln, as Delphi allows.
procedure Writeln(params A: array of Object); overload;

// ---- Extras for the benchmark program (samples/benchmark/cli) ----
type
  TObject = public Object;
  TReplaceFlag = public enum (rfReplaceAll, rfIgnoreCase);
  TReplaceFlags = public set of TReplaceFlag;
  TFloatFormat = public enum (ffGeneral, ffExponent, ffFixed, ffNumber, ffCurrency);
  // Delphi's Text file variable, reduced to the one value Writeln takes: stderr.
  TTextFile = public class
  end;
  ENotSupportedException = public class(Exception)
  end;

const
  sLineBreak = #10;

var
  ErrOutput: TTextFile := new TTextFile;
  ExitCode: Integer := 0;

procedure Writeln; overload;
procedure Write(const A: String); overload;
procedure Writeln(const F: TTextFile; params A: array of Object); overload;
function ParamCount: Integer;
function StringOfChar(AChar: Char; ACount: Integer): String;
function StringReplace(const S, AOld, ANew: String; AFlags: TReplaceFlags): String;
function Pos(const ASub, S: String): Integer;
function LowerCase(const S: String): String;
function TrimRight(const S: String): String;
function CompareText(const A, B: String): Integer;
function Round(AValue: Double): Int64;
function Trunc(AValue: Double): Int64;
function Sqr(AValue: Double): Double;
function Sqrt(AValue: Double): Double;
function Odd(AValue: Int64): Boolean;
function FloatToStrF(AValue: Double; AFormat: TFloatFormat; APrecision, ADigits: Integer;
  const ASettings: TFormatSettings): String;
function TryStrToInt(const S: String; var AValue: Integer): Boolean;
function TryStrToUInt64(const S: String; var AValue: UInt64): Boolean;
procedure Val(const S: String; var AValue: UInt64; var ACode: Integer);
function Random: Double; overload;
procedure FreeAndNil<T>(var AObject: T);
function GetRandSeed: Integer;
procedure SetRandSeed(AValue: Integer);
// Delphi's RandSeed: assigning it reseeds the global Random.
property RandSeed: Integer read GetRandSeed write SetRandSeed;

implementation

constructor Exception.Create(const AMsg: String);
begin
  inherited Create(AMsg);
end;

method TObjectHelper.Free;
begin
end;

method TObjectHelper.ClassName: String;
begin
  Result := self.GetType.Name;
end;

procedure Halt(ACode: Integer);
begin
  Environment.Exit(ACode);
end;

class function TThread.GetTickCount64: UInt64;
begin
  Result := UInt64(DateTime.UtcNow.Ticks div 10000);
end;

// Delphi's Format for the specifiers this repo uses: %d %s %x %f (and %F), with an
// optional '-', a width (or '*', taken from the arguments) and a precision.
function Format(const AFormat: String; const AArgs: array of Object): String;
begin
  var lSb := new StringBuilder;
  var lArg := 0;
  var i := 0;
  var n := AFormat.Length;
  while i < n do
  begin
    if AFormat[i] <> '%' then
    begin
      lSb.Append(AFormat[i]);
      inc(i);
      continue;
    end;
    inc(i);
    if i >= n then break;
    if AFormat[i] = '%' then
    begin
      lSb.Append('%');
      inc(i);
      continue;
    end;
    var lLeft := False;
    var lWidth := 0;
    var lPrec := -1;
    if AFormat[i] = '-' then
    begin
      lLeft := True;
      inc(i);
    end;
    if AFormat[i] = '*' then
    begin
      lWidth := Integer(BoxedToInt64(AArgs[lArg]));
      inc(lArg);
      inc(i);
    end
    else
      while (i < n) and (AFormat[i] >= '0') and (AFormat[i] <= '9') do
      begin
        lWidth := lWidth * 10 + (ord(AFormat[i]) - ord('0'));
        inc(i);
      end;
    if (i < n) and (AFormat[i] = '.') then
    begin
      inc(i);
      lPrec := 0;
      while (i < n) and (AFormat[i] >= '0') and (AFormat[i] <= '9') do
      begin
        lPrec := lPrec * 10 + (ord(AFormat[i]) - ord('0'));
        inc(i);
      end;
    end;
    var lSpec := AFormat[i];
    inc(i);
    var lText: String;
    case lSpec of
      'd', 'D': lText := BoxedToInt64(AArgs[lArg]).ToString;
      'x', 'X': lText := IntToHex(BoxedToInt64(AArgs[lArg]), 1);
      'f', 'F': lText := FixedText(BoxedToDouble(AArgs[lArg]), iif(lPrec < 0, 2, lPrec));
    else
      lText := AArgs[lArg].ToString;
    end;
    inc(lArg);
    if lText.Length < lWidth then
      if lLeft then
        lText := lText + StringOfChar(' ', lWidth - lText.Length)
      else
        lText := StringOfChar(' ', lWidth - lText.Length) + lText;
    lSb.Append(lText);
  end;
  Result := lSb.ToString;
end;

constructor Exception.CreateFmt(const AFormat: String; const AArgs: array of Object);
begin
  inherited Create(Format(AFormat, AArgs));
end;

class function TFormatSettings.Create: TFormatSettings;
begin
  Result.DecimalSeparator := '.';
end;

class function TFormatSettings.Create(const ALocale: String): TFormatSettings;
begin
  Result.DecimalSeparator := '.';
end;

var
  GRandom: RemObjects.Elements.RTL.Random;

function Random(ARange: Integer): Integer;
begin
  if GRandom = nil then
    GRandom := new RemObjects.Elements.RTL.Random;
  Result := GRandom.NextInt(ARange);
end;

function IntToStr(AValue: Int64): String;
begin
  Result := AValue.ToString;
end;

function UIntToStr(AValue: UInt64): String;
begin
  Result := AValue.ToString;
end;

function IntToHex(AValue: Int64; ADigits: Integer): String;
begin
  var lBits := UInt64(AValue);
  Result := '';
  repeat
    var lNibble := Integer(lBits and $F);
    Result := Char(iif(lNibble < 10, ord('0') + lNibble, ord('A') + lNibble - 10)) + Result;
    lBits := lBits shr 4;
  until lBits = 0;
  while Result.Length < ADigits do
    Result := '0' + Result;
end;

function StrToInt(const S: String): Integer;
begin
  var lNeg := (S.Length > 0) and (S[0] = '-');
  var lValue := StrToUInt64(iif(lNeg, S.Substring(1), S));
  Result := iif(lNeg, -Int64(lValue), Int64(lValue));
end;

// Decimal floating-point text -> Double: [-]digits[.digits][e[+-]digits].
// Accumulates the digits as an integer and scales once, which is accurate to
// well inside the 1e-12 the fixtures are compared at.
function StrToFloat(const S: String; const AFormat: TFormatSettings): Double;
begin
  var i := 0;
  var lNeg := False;
  if (i < S.Length) and ((S[i] = '-') or (S[i] = '+')) then
  begin
    lNeg := S[i] = '-';
    inc(i);
  end;
  var lMantissa: Double := 0;
  var lScale := 0;
  var lSeenPoint := False;
  while i < S.Length do
  begin
    var lC := S[i];
    if (lC >= '0') and (lC <= '9') then
    begin
      lMantissa := lMantissa * 10 + (ord(lC) - ord('0'));
      if lSeenPoint then dec(lScale);
    end
    else if (lC = '.') and not lSeenPoint then
      lSeenPoint := True
    else
      break;
    inc(i);
  end;
  if (i < S.Length) and ((S[i] = 'e') or (S[i] = 'E')) then
  begin
    inc(i);
    var lExpNeg := False;
    if (i < S.Length) and ((S[i] = '-') or (S[i] = '+')) then
    begin
      lExpNeg := S[i] = '-';
      inc(i);
    end;
    var lExp := 0;
    while (i < S.Length) and (S[i] >= '0') and (S[i] <= '9') do
    begin
      lExp := lExp * 10 + (ord(S[i]) - ord('0'));
      inc(i);
    end;
    lScale := lScale + iif(lExpNeg, -lExp, lExp);
  end;
  Result := lMantissa;
  var lP := 1.0;
  var lCount := iif(lScale < 0, -lScale, lScale);
  for k: Integer := 1 to lCount do
    lP := lP * 10;
  if lScale < 0 then
    Result := Result / lP
  else
    Result := Result * lP;
  if lNeg then
    Result := -Result;
end;

function Abs(AValue: Double): Double;
begin
  if AValue < 0 then Result := -AValue else Result := AValue;
end;

function SameText(const A, B: String): Boolean;
begin
  // ASCII-only fold: ToLowerInvariant drags in a locale table that isn't linked.
  Result := A.Length = B.Length;
  if not Result then
    exit;
  for i: Integer := 0 to A.Length - 1 do
  begin
    var lA := A[i];
    var lB := B[i];
    if (lA >= 'A') and (lA <= 'Z') then lA := Char(ord(lA) + 32);
    if (lB >= 'A') and (lB <= 'Z') then lB := Char(ord(lB) + 32);
    if lA <> lB then
    begin
      Result := False;
      exit;
    end;
  end;
end;

function Trim(const S: String): String;
begin
  Result := S.Trim;
end;

function StrToUInt64(const S: String): UInt64;
begin
  Result := 0;
  var lHex := (S.Length > 0) and (S[0] = '$');
  for i: Integer := iif(lHex, 1, 0) to S.Length - 1 do
  begin
    var lC := S[i];
    var lDigit: Integer;
    if (lC >= '0') and (lC <= '9') then
      lDigit := ord(lC) - ord('0')
    else if lHex and (lC >= 'a') and (lC <= 'f') then
      lDigit := ord(lC) - ord('a') + 10
    else if lHex and (lC >= 'A') and (lC <= 'F') then
      lDigit := ord(lC) - ord('A') + 10
    else
      raise new Exception('Invalid integer: ' + S);
    if lHex then
      Result := (Result shl 4) or UInt64(lDigit)
    else
      Result := Result * 10 + UInt64(lDigit);
  end;
end;

function Copy(const S: String; AIndex, ACount: Integer): String;
begin
  // Delphi's Copy clamps to the string; Substring throws.
  if (S = nil) or (AIndex > S.Length) or (ACount <= 0) then exit '';
  if AIndex < 1 then AIndex := 1;
  if ACount > S.Length - (AIndex - 1) then ACount := S.Length - (AIndex - 1);
  Result := S.Substring(AIndex - 1, ACount);
end;

procedure FillChar(var A: array[0..255] of UInt32; ASize: Integer; AValue: Byte);
begin
  for i: Integer := 0 to 255 do
    A[i] := 0;
end;

procedure FillChar(var A: array[0..255] of UInt64; ASize: Integer; AValue: Byte);
begin
  for i: Integer := 0 to 255 do
    A[i] := 0;
end;

function ExtractFilePath(const AFileName: String): String;
begin
  var lPos := AFileName.LastIndexOf('/');
  if lPos < 0 then
    Result := ''
  else
    Result := AFileName.Substring(0, lPos + 1);
end;

function ParamStr(AIndex: Integer): String;
begin
  // Island has no reliable path to the running executable (the argument list
  // omits it, and Environment.GetCommandLine crashes). The test runner only uses
  // it to find ../tests/data relative to the binary, and the repo convention is
  // to run binaries from the repo root with them in out/, so report that.
  if AIndex = 0 then
    Result := Environment.CurrentDirectory + '/out/program'
  else
  begin
    // Like Delphi, an index past the last argument gives an empty string.
    var lArgs := Environment.GetCommandLineArgs;
    if AIndex - 1 < length(lArgs) then
      Result := lArgs[AIndex - 1]
    else
      Result := '';
  end;
end;


class function TFormatSettings.Invariant: TFormatSettings;
begin
  Result.DecimalSeparator := '.';
  Result.ThousandSeparator := ',';
end;

procedure Writeln(params A: array of Object);
begin
  var lSb := new StringBuilder;
  for each lPart in A do
    lSb.Append(lPart.ToString);
  Console.WriteLine(lSb.ToString);
end;

// Island's Console has no stderr, so a Writeln to ErrOutput goes to stdout.
procedure Writeln(const F: TTextFile; params A: array of Object);
begin
  var lSb := new StringBuilder;
  for each lPart in A do
    lSb.Append(lPart.ToString);
  Console.WriteLine(lSb.ToString);
end;

procedure Writeln;
begin
  Console.WriteLine('');
end;

procedure Write(const A: String);
begin
  Console.Write(A);
end;

function ParamCount: Integer;
begin
  Result := length(Environment.GetCommandLineArgs);
end;

function StringOfChar(AChar: Char; ACount: Integer): String;
begin
  var lSb := new StringBuilder;
  for i: Integer := 1 to ACount do
    lSb.Append(AChar);
  Result := lSb.ToString;
end;

// Always replaces every occurrence, which is the only way the benchmark calls it.
function StringReplace(const S, AOld, ANew: String; AFlags: TReplaceFlags): String;
begin
  Result := S.Replace(AOld, ANew);
end;

function Pos(const ASub, S: String): Integer;
begin
  // Delphi strings are never nil; an unset Oxygene string field is.
  if (S = nil) or (ASub = nil) then exit 0;
  Result := S.IndexOf(ASub) + 1;
end;

function FoldChar(AChar: Char): Char;
begin
  if (AChar >= 'A') and (AChar <= 'Z') then
    Result := Char(ord(AChar) + 32)
  else
    Result := AChar;
end;

function LowerCase(const S: String): String;
begin
  var lSb := new StringBuilder;
  for i: Integer := 0 to S.Length - 1 do
    lSb.Append(FoldChar(S[i]));
  Result := lSb.ToString;
end;

function TrimRight(const S: String): String;
begin
  var lEnd := S.Length;
  while (lEnd > 0) and ((S[lEnd - 1] = ' ') or (S[lEnd - 1] = #9) or (S[lEnd - 1] = #10) or (S[lEnd - 1] = #13)) do
    dec(lEnd);
  Result := S.Substring(0, lEnd);
end;

function CompareText(const A, B: String): Integer;
begin
  var lN := iif(A.Length < B.Length, A.Length, B.Length);
  for i: Integer := 0 to lN - 1 do
  begin
    var lA := FoldChar(A[i]);
    var lB := FoldChar(B[i]);
    if lA <> lB then
    begin
      Result := ord(lA) - ord(lB);
      exit;
    end;
  end;
  Result := A.Length - B.Length;
end;

function Round(AValue: Double): Int64;
begin
  if AValue >= 0 then
    Result := Int64(AValue + 0.5)
  else
    Result := Int64(AValue - 0.5);
end;

function Trunc(AValue: Double): Int64;
begin
  Result := Int64(AValue);
end;

function Sqr(AValue: Double): Double;
begin
  Result := AValue * AValue;
end;

function Sqrt(AValue: Double): Double;
begin
  Result := Math.Sqrt(AValue);
end;

function Odd(AValue: Int64): Boolean;
begin
  Result := (AValue and 1) <> 0;
end;

// Fixed notation with ADecimals places, rounded half away from zero. Values
// stay far below 2^63 / 10^ADecimals in the benchmark.
function FixedText(AValue: Double; ADecimals: Integer): String;
begin
  var lNeg := AValue < 0;
  if lNeg then AValue := -AValue;
  var lScale: Int64 := 1;
  for i: Integer := 1 to ADecimals do
    lScale := lScale * 10;
  var lScaled := Int64(AValue * lScale + 0.5);
  var lWhole := lScaled div lScale;
  var lFrac := lScaled mod lScale;
  Result := lWhole.ToString;
  if ADecimals > 0 then
  begin
    var lF := lFrac.ToString;
    while lF.Length < ADecimals do
      lF := '0' + lF;
    Result := Result + '.' + lF;
  end;
  if lNeg then Result := '-' + Result;
end;

function FloatToStrF(AValue: Double; AFormat: TFloatFormat; APrecision, ADigits: Integer;
  const ASettings: TFormatSettings): String;
begin
  Result := FixedText(AValue, ADigits);
end;

// Unboxing uses `as`: a plain cast such as NativeInt(AValue) reinterprets the
// object reference (it yields an address), it does not unbox.
function BoxedToInt64(AValue: Object): Int64;
begin
  if AValue is Int32 then Result := AValue as Int32
  else if AValue is NativeInt then Result := AValue as NativeInt
  else if AValue is Int64 then Result := AValue as Int64
  else if AValue is UInt32 then Result := AValue as UInt32
  else if AValue is UInt64 then Result := Int64(AValue as UInt64)
  else if AValue is Int16 then Result := AValue as Int16
  else if AValue is Byte then Result := AValue as Byte
  else Result := 0;
end;

function BoxedToDouble(AValue: Object): Double;
begin
  if AValue is Double then Result := AValue as Double
  else if AValue is Single then Result := AValue as Single
  else Result := BoxedToInt64(AValue);
end;

function TryStrToInt(const S: String; var AValue: Integer): Boolean;
begin
  Result := False;
  try
    AValue := StrToInt(S);
    Result := True;
  except
  end;
end;

procedure Val(const S: String; var AValue: UInt64; var ACode: Integer);
begin
  ACode := 0;
  try
    AValue := StrToUInt64(S);
  except
    ACode := 1;
  end;
end;

function Random: Double;
begin
  if GRandom = nil then
    GRandom := new RemObjects.Elements.RTL.Random;
  Result := GRandom.NextDouble;
end;

procedure FreeAndNil<T>(var AObject: T);
begin
  AObject := nil;
end;


var
  GRandSeed: Integer := 0;

function GetRandSeed: Integer;
begin
  Result := GRandSeed;
end;

procedure SetRandSeed(AValue: Integer);
begin
  GRandSeed := AValue;
  GRandom := new RemObjects.Elements.RTL.Random(AValue);
end;


function TryStrToUInt64(const S: String; var AValue: UInt64): Boolean;
begin
  Result := False;
  if S.Length = 0 then exit;
  try
    AValue := StrToUInt64(S);
    Result := True;
  except
  end;
end;

end.
