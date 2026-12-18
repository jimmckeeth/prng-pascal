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
procedure Writeln(const A, B: String); overload;
procedure Writeln(const A, B, C: String); overload;
procedure Writeln(const A, B, C, D: String); overload;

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

procedure Writeln(const A, B, C, D: String);
begin
  Console.WriteLine(A + B + C + D);
end;

class function TThread.GetTickCount64: UInt64;
begin
  Result := UInt64(DateTime.UtcNow.Ticks div 10000);
end;

// Substitutes %d and %s, in order, with each argument's ToString. That is the
// whole of the format language src/ and the test runner use.
function Format(const AFormat: String; const AArgs: array of Object): String;
begin
  Result := '';
  var lArg := 0;
  var i := 0;
  while i < AFormat.Length do
  begin
    if (AFormat[i] = '%') and (i + 1 < AFormat.Length) and (lArg < length(AArgs)) then
    begin
      Result := Result + AArgs[lArg].ToString;
      inc(lArg);
      inc(i, 2);
    end
    else
    begin
      Result := Result + AFormat[i];
      inc(i);
    end;
  end;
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

procedure Writeln(const A, B, C: String);
begin
  Console.WriteLine(A + B + C);
end;

procedure Writeln(const A, B: String);
begin
  Console.WriteLine(A + B);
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

end.
