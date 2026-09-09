unit Holon.LowDiscSeq.TestRunner;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

interface

uses
  SysUtils, Classes, Holon.LowDiscSeq.Interfaces;

type
  // Builds the axis under test from a fixture row's first column (its base,
  // dimension index, or similar single integer parameter).
  TAxisFactory = function(AParam: Integer): IQuasiRandomSequence;
  // Builds the point stream under test from a fixture row's dimension count.
  TPointStreamFactory = function(ADimensions: Integer): IQuasiRandomPointStream;

// Checks tests/data/<AName>.csv against the axis AFactory builds. Each row is
// one integer parameter, then one expected NextSample value per step; the
// header row and blank lines are skipped. Values are compared within AEpsilon
// rather than exactly -- only base-2 sequences are exact in binary floating
// point, the same way 1/3 is not exact in decimal.
procedure RunAxisFixture(const AName: string; AFactory: TAxisFactory;
  AEpsilon: Double = 1e-12);

// Same shape, but each fixture row is a dimension count followed by however
// many successive points fit evenly into the remaining columns, each point
// serialized as that many consecutive coordinate columns.
procedure RunPointStreamFixture(const AName: string; AFactory: TPointStreamFactory;
  AEpsilon: Double = 1e-12);

implementation

var
  FS: TFormatSettings;

function LoadFixture(const AName: string; ARows: TStringList): string;
begin
  Result := ExtractFilePath(ParamStr(0)) + '../tests/data/' + AName + '.csv';
  ARows.LoadFromFile(Result);
end;

procedure RunAxisFixture(const AName: string; AFactory: TAxisFactory;
  AEpsilon: Double);
var
  Rows, Cols: TStringList;
  Path: string;
  i, j, RowCount, Values, Param: Integer;
  Expected, Actual: Double;
  Axis: IQuasiRandomSequence;
begin
  RowCount := 0;
  Values := 0;
  Rows := TStringList.Create;
  Cols := TStringList.Create;
  try
    Path := LoadFixture(AName, Rows);
    Cols.StrictDelimiter := True;
    Cols.Delimiter := ',';

    for i := 1 to Rows.Count - 1 do
    begin
      if Trim(Rows[i]) = '' then
        Continue;
      Cols.DelimitedText := Rows[i];
      if Cols.Count < 2 then
        Continue;

      Param := StrToInt(Trim(Cols[0]));
      Inc(RowCount);
      Axis := AFactory(Param);

      for j := 1 to Cols.Count - 1 do
      begin
        Expected := StrToFloat(Trim(Cols[j]), FS);
        Actual := Axis.NextSample;
        if Abs(Actual - Expected) > AEpsilon then
        begin
          Writeln(Format('%s failed: line %d (param %d), step %d: ' +
            'expected %.15g, got %.15g', [AName, i + 1, Param, j,
            Expected, Actual]));
          Halt(1);
        end;
        Inc(Values);
      end;
    end;

    if Values = 0 then
    begin
      Writeln(Format('%s failed: %s contained no data rows', [AName, Path]));
      Halt(1);
    end;

    Writeln(Format('%s: %d values matched across %d rows.',
      [AName, Values, RowCount]));
  finally
    Rows.Free;
    Cols.Free;
  end;
end;

procedure RunPointStreamFixture(const AName: string; AFactory: TPointStreamFactory;
  AEpsilon: Double);
var
  Rows, Cols: TStringList;
  Path: string;
  i, j, k, RowCount, Values, Dimensions, NumPoints: Integer;
  Expected, Actual: Double;
  Stream: IQuasiRandomPointStream;
  Point: TQuasiRandomPoint;
begin
  RowCount := 0;
  Values := 0;
  Rows := TStringList.Create;
  Cols := TStringList.Create;
  try
    Path := LoadFixture(AName, Rows);
    Cols.StrictDelimiter := True;
    Cols.Delimiter := ',';

    for i := 1 to Rows.Count - 1 do
    begin
      if Trim(Rows[i]) = '' then
        Continue;
      Cols.DelimitedText := Rows[i];
      if Cols.Count < 2 then
        Continue;

      Dimensions := StrToInt(Trim(Cols[0]));
      if ((Cols.Count - 1) mod Dimensions) <> 0 then
      begin
        Writeln(Format('%s failed: line %d has %d coordinate columns, not a ' +
          'multiple of %d dimensions', [AName, i + 1, Cols.Count - 1, Dimensions]));
        Halt(1);
      end;
      NumPoints := (Cols.Count - 1) div Dimensions;
      Inc(RowCount);
      Stream := AFactory(Dimensions);

      for j := 0 to NumPoints - 1 do
      begin
        Point := Stream.NextPoint;
        for k := 0 to Dimensions - 1 do
        begin
          Expected := StrToFloat(Trim(Cols[1 + j * Dimensions + k]), FS);
          Actual := Point[k];
          if Abs(Actual - Expected) > AEpsilon then
          begin
            Writeln(Format('%s failed: line %d (dimensions %d), point %d, ' +
              'coord %d: expected %.15g, got %.15g', [AName, i + 1, Dimensions,
              j + 1, k, Expected, Actual]));
            Halt(1);
          end;
          Inc(Values);
        end;
      end;
    end;

    if Values = 0 then
    begin
      Writeln(Format('%s failed: %s contained no data rows', [AName, Path]));
      Halt(1);
    end;

    Writeln(Format('%s: %d values matched across %d rows.',
      [AName, Values, RowCount]));
  finally
    Rows.Free;
    Cols.Free;
  end;
end;

initialization
  FS.DecimalSeparator := '.';
  FS.ThousandSeparator := ',';

end.
