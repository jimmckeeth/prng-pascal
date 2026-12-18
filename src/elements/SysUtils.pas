// Elements (Island) shim: stands in for the slice of Delphi/FPC SysUtils that
// this repo's sources and test harness use, so they compile unchanged. Not part
// of the Delphi/FPC builds -- those never see this folder.
unit SysUtils;

interface

type
  // Delphi's TInterfacedObject, over Island's InterfacedObject.
  TInterfacedObject = public class(InterfacedObject)
  end;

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
function Trim(const S: String): String;
function StrToUInt64(const S: String): UInt64;
function ExtractFilePath(const AFileName: String): String;
function ParamStr(AIndex: Integer): String;
procedure Halt(ACode: Integer);
// The runner prints several pieces in one Writeln, as Delphi allows.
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

function Trim(const S: String): String;
begin
  Result := S.Trim;
end;

function StrToUInt64(const S: String): UInt64;
begin
  Result := 0;
  for i: Integer := 0 to S.Length - 1 do
  begin
    var lC := S[i];
    if (lC < '0') or (lC > '9') then
      raise new Exception('Invalid integer: ' + S);
    Result := Result * 10 + UInt64(ord(lC) - ord('0'));
  end;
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
  Result := Environment.GetCommandLineArgs[AIndex];
end;

end.
