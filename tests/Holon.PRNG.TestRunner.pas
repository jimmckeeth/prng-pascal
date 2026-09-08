unit Holon.PRNG.TestRunner;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

interface

uses
  SysUtils, Classes, Holon.PRNG.Core;

type
  // Builds the generator under test from a fixture row's first two columns.
  TPRNGFactory = function(ASeed, AParam: UInt64): TCustomPRNG;
  // Draws one value from the generator, matching what the fixture records.
  TPRNGSampler = function(APRNG: TCustomPRNG): UInt64;

// Draws a full 32-bit result. This is the default sampler.
function SampleNext(APRNG: TCustomPRNG): UInt64;
// Draws a single bit, for fixtures that record the native output of a TBitPRNG.
function SampleBit(APRNG: TCustomPRNG): UInt64;

// Checks tests/data/<AName>.csv against the generator AFactory builds, writing a
// description of the first mismatch and halting with exit code 1. Each row is a
// seed, the generator's parameter, then one expected value per step; the header
// row and blank lines are skipped.
procedure RunFixture(const AName: string; AFactory: TPRNGFactory;
  ASampler: TPRNGSampler = nil);

implementation

function SampleNext(APRNG: TCustomPRNG): UInt64;
begin
  Result := APRNG.Next;
end;

function SampleBit(APRNG: TCustomPRNG): UInt64;
begin
  Result := TBitPRNG(APRNG).NextBit;
end;

procedure RunFixture(const AName: string; AFactory: TPRNGFactory;
  ASampler: TPRNGSampler);
var
  Rows, Cols: TStringList;
  Path: string;
  i, j, Rows_, Values: Integer;
  Seed, Param, Expected, Actual: UInt64;
  PRNG: TCustomPRNG;
begin
  if not Assigned(ASampler) then
    ASampler := SampleNext;

  Path := ExtractFilePath(ParamStr(0)) + '../tests/data/' + AName + '.csv';
  Rows_ := 0;
  Values := 0;

  Rows := TStringList.Create;
  Cols := TStringList.Create;
  try
    Rows.LoadFromFile(Path);
    Cols.StrictDelimiter := True;
    Cols.Delimiter := ',';

    // Row 0 is the header.
    for i := 1 to Rows.Count - 1 do
    begin
      if Trim(Rows[i]) = '' then
        Continue;
      Cols.DelimitedText := Rows[i];
      if Cols.Count < 3 then
        Continue;

      Seed := StrToUInt64(Trim(Cols[0]));
      Param := StrToUInt64(Trim(Cols[1]));
      Inc(Rows_);

      PRNG := AFactory(Seed, Param);
      try
        for j := 2 to Cols.Count - 1 do
        begin
          Expected := StrToUInt64(Trim(Cols[j]));
          Actual := ASampler(PRNG);
          if Actual <> Expected then
          begin
            Writeln(Format('%s failed: line %d (seed %d, param %d), step %d: ' +
              'expected %d, got %d', [AName, i + 1, Seed, Param, j - 1,
              Expected, Actual]));
            Halt(1);
          end;
          Inc(Values);
        end;
      finally
        PRNG.Free;
      end;
    end;

    // An unreadable or truncated fixture would otherwise report success.
    if Values = 0 then
    begin
      Writeln(Format('%s failed: %s contained no data rows', [AName, Path]));
      Halt(1);
    end;

    Writeln(Format('%s: %d values matched across %d rows.',
      [AName, Values, Rows_]));
  finally
    Rows.Free;
    Cols.Free;
  end;
end;

end.
