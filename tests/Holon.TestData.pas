unit Holon.TestData;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}

interface

// Full path of tests/data/<AFileName>. The test binary may sit anywhere below
// the repo root -- out/ for the fpc command line, out/<Platform>/<Config>/ for
// the Delphi projects -- so this walks up from the executable's folder until
// it finds a tests/data folder. Falls back to the one-level-up path, so a
// missing fixture still fails with a sensible file name.
function TestDataPath(const AFileName: string): string;

implementation

uses
  SysUtils;

function TestDataPath(const AFileName: string): string;
const
  MaxDepth = 6;
var
  Dir, Parent: string;
  i: Integer;
begin
  Dir := ExcludeTrailingPathDelimiter(ExtractFilePath(ExpandFileName(ParamStr(0))));
  for i := 1 to MaxDepth do
  begin
    Result := IncludeTrailingPathDelimiter(Dir) + 'tests' + PathDelim + 'data' +
      PathDelim + AFileName;
    if DirectoryExists(IncludeTrailingPathDelimiter(Dir) + 'tests' + PathDelim + 'data') then
      Exit;
    Parent := ExcludeTrailingPathDelimiter(ExtractFilePath(Dir));
    if (Parent = '') or (Parent = Dir) then
      Break;
    Dir := Parent;
  end;
  Result := ExtractFilePath(ParamStr(0)) + '../tests/data/' + AFileName;
end;

end.
