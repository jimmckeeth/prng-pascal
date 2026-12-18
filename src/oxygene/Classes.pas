// Elements (Island) shim: the part of Delphi's TStringList the test runner uses.
unit Classes;

interface

uses
  SysUtils;

type
  TStringList = public class
  private
    FItems: List<String>;
    FDelimitedText: String;
    function GetCount: Integer;
    function GetItem(AIndex: Integer): String;
    procedure SetDelimitedText(const AValue: String);
  public
    constructor Create;
    procedure LoadFromFile(const AFileName: String);
    function Add(const AItem: String): Integer;
    property Count: Integer read GetCount;
    property Items[AIndex: Integer]: String read GetItem; default;
    // Delimiter is always ',' and StrictDelimiter always True in the runner;
    // both are accepted and ignored.
    property StrictDelimiter: Boolean read write;
    property Delimiter: Char read write;
    property DelimitedText: String read FDelimitedText write SetDelimitedText;
  end;

implementation

constructor TStringList.Create;
begin
  FItems := new List<String>;
end;

function TStringList.GetCount: Integer;
begin
  Result := FItems.Count;
end;

function TStringList.GetItem(AIndex: Integer): String;
begin
  Result := FItems[AIndex];
end;

function TStringList.Add(const AItem: String): Integer;
begin
  FItems.Add(AItem);
  Result := FItems.Count - 1;
end;

procedure TStringList.LoadFromFile(const AFileName: String);
begin
  FItems.Clear;
  var lText := RemObjects.Elements.RTL.File.ReadText(AFileName);
  for each lLine in lText.Replace(#13, '').Split(#10) do
    FItems.Add(lLine);
  // Like Delphi, a final line terminator does not start another (empty) line.
  if (FItems.Count > 0) and (FItems[FItems.Count - 1] = '') then
    FItems.RemoveAt(FItems.Count - 1);
end;

procedure TStringList.SetDelimitedText(const AValue: String);
begin
  FDelimitedText := AValue;
  FItems.Clear;
  for each lPart in AValue.Split(',') do
    FItems.Add(lPart);
end;

end.
