unit Holon.CSPRNG.TestRunner;

{$I ../src/Holon.PRNG.inc}

interface

uses
  SysUtils, Classes, Holon.CSPRNG.Core;

type
  TWordArray = array of UInt64;
  // Builds the generator under test from a fixture row's seed words, which may
  // be fewer than the generator's full seed; the factory zero-pads.
  TSeedWordsFactory = function(const AWords: TWordArray): TCustomCSPRNG;
  TCSPRNGSampler = function(ACSPRNG: TCustomCSPRNG): UInt64;

// Draws a full 32-bit result. This is the default sampler.
function SampleNext(ACSPRNG: TCustomCSPRNG): UInt64;

// Checks tests/data/<AName>.csv for generators seeded by a block of words. Each
// row is the seed as one hex string (AHexDigits digits per word, trailing zero
// words omitted), then one expected value per step in decimal; the header row
// and blank lines are skipped.
procedure RunSeedWordsFixture(const AName: string; AHexDigits: Integer;
  AFactory: TSeedWordsFactory; ASampler: TCSPRNGSampler = nil);

implementation

function SampleNext(ACSPRNG: TCustomCSPRNG): UInt64;
begin
  Result := ACSPRNG.Next;
end;

procedure RunSeedWordsFixture(const AName: string; AHexDigits: Integer;
  AFactory: TSeedWordsFactory; ASampler: TCSPRNGSampler);
var
  Rows, Cols: TStringList;
  Path, Hex: string;
  i, j, k, NRows, Values: Integer;
  Words: TWordArray;
  Expected, Actual: UInt64;
  CSPRNG: TCustomCSPRNG;
begin
  if not Assigned(ASampler) then
    ASampler := SampleNext;

  Path := ExtractFilePath(ParamStr(0)) + '../tests/data/' + AName + '.csv';
  NRows := 0;
  Values := 0;

  Rows := TStringList.Create;
  Cols := TStringList.Create;
  try
    Rows.LoadFromFile(Path);
    Cols.StrictDelimiter := True;
    Cols.Delimiter := ',';

    for i := 1 to Rows.Count - 1 do
    begin
      if Trim(Rows[i]) = '' then
        Continue;
      Cols.DelimitedText := Rows[i];
      if Cols.Count < 3 then
        Continue;

      Hex := Trim(Cols[0]);
      SetLength(Words, Length(Hex) div AHexDigits);
      for k := 0 to High(Words) do
        Words[k] := StrToUInt64('$' + Copy(Hex, k * AHexDigits + 1, AHexDigits));
      Inc(NRows);

      CSPRNG := AFactory(Words);
      try
        for j := 1 to Cols.Count - 1 do
        begin
          Expected := StrToUInt64(Trim(Cols[j]));
          Actual := ASampler(CSPRNG);
          if Actual <> Expected then
          begin
            Writeln(Format('%s failed: line %d, step %d: expected %u, got %u',
              [AName, i + 1, j, Expected, Actual]));
            Halt(1);
          end;
          Inc(Values);
        end;
      finally
        CSPRNG.Free;
      end;
    end;

    // An unreadable or truncated fixture would otherwise report success.
    if Values = 0 then
    begin
      Writeln(Format('%s failed: %s contained no data rows', [AName, Path]));
      Halt(1);
    end;

    Writeln(Format('%s: %d values matched across %d rows.',
      [AName, Values, NRows]));
  finally
    Rows.Free;
    Cols.Free;
  end;
end;

end.
