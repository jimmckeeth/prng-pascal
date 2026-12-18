// Elements (Island) stand-in for tests/Holon.TestData.pas. The original walks up
// from the executable's folder, which Island cannot reliably find, so this walks
// up from the working directory instead (tests/data is found when the binary is
// run from the repo root, or anywhere below it). Same contract: the full path of
// tests/data/<AFileName>, falling back to the one-level-up guess.
unit Holon.TestData;

interface

function TestDataPath(const AFileName: string): string;

implementation

function TestDataPath(const AFileName: string): string;
begin
  var lSep := RemObjects.Elements.RTL.Path.DirectorySeparatorChar;
  var lDir := Environment.CurrentDirectory;
  for i: Integer := 1 to 6 do
  begin
    var lCandidate := lDir + lSep + 'tests' + lSep + 'data' + lSep + AFileName;
    if RemObjects.Elements.RTL.File.Exists(lCandidate) then
      exit lCandidate;
    var lSlash := lDir.LastIndexOf(lSep);
    if lSlash <= 0 then
      break;
    lDir := lDir.Substring(0, lSlash);
  end;
  Result := Environment.CurrentDirectory + lSep + 'tests' + lSep + 'data' + lSep + AFileName;
end;

end.
