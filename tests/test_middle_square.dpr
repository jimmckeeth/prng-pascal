program test_middle_square;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils, Classes,
  prng.middle_square in '../src/prng.middle_square.pas';

procedure RunTests;
var
  CSVList, LineParts: TStringList;
  i, j: Integer;
  Seed: UInt64;
  Digits: Integer;
  ExpectedVals: array of UInt64;
  PRNG: TMiddleSquare;
  Actual: UInt64;
begin
  CSVList := TStringList.Create;
  LineParts := TStringList.Create;
  try
    CSVList.LoadFromFile(ExtractFilePath(ParamStr(0)) + '../test-data/middle_square.csv');
    // Skip header
    for i := 1 to CSVList.Count - 1 do
    begin
      if Trim(CSVList[i]) = '' then Continue;
      
      LineParts.Clear;
      LineParts.StrictDelimiter := True;
      LineParts.Delimiter := ',';
      LineParts.DelimitedText := CSVList[i];
      
      if LineParts.Count >= 7 then
      begin
        Seed := StrToInt64(LineParts[0]);
        Digits := StrToInt(LineParts[1]);
        SetLength(ExpectedVals, 5);
        for j := 0 to 4 do
          ExpectedVals[j] := StrToInt64(LineParts[2 + j]);
          
        PRNG := TMiddleSquare.Create(Seed, Digits);
        try
          for j := 0 to 4 do
          begin
            Actual := PRNG.Next;
            if Actual <> ExpectedVals[j] then
            begin
              Writeln(Format('Test failed for Seed %d at step %d. Expected %d, got %d', 
                [Seed, j + 1, ExpectedVals[j], Actual]));
              Halt(1);
            end;
          end;
        finally
          PRNG.Free;
        end;
      end;
    end;
    Writeln('All middle-square tests passed successfully.');
  finally
    CSVList.Free;
    LineParts.Free;
  end;
end;

begin
  try
    RunTests;
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
