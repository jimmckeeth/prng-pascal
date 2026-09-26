program test_prng_provider;

{$I ../src/Holon.PRNG.inc}

// Verifies Holon.PRNG.Provider's registry plumbing -- that CreatePRNG wires
// each registered name to the right class -- not the algorithms themselves,
// which are already fixture-tested by tests/test_<name>.dpr. For every name
// whose fixture is sampled via SampleNext (everything except bbs/lfsr, whose
// TBitPRNG fixtures record individual bits rather than packed Next words),
// this reads the same tests/data/<name>.csv row and checks CreatePRNG's
// output against it. bbs/lfsr just get a smoke check: called through the
// provider, do they run without raising.

uses
  SysUtils, Classes,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.Interfaces in '../src/Holon.PRNG.Interfaces.pas',
  Holon.PRNG.Provider in '../src/Holon.PRNG.Provider.pas';

const
  // TBitPRNG-based generators: IPRNG only exposes packed Next, not NextBit, so
  // these can't be checked against their bit-level fixture the way the others
  // can -- see test_bbs.dpr / test_lfsr.dpr for the real bit-level validation.
  BitBased: array[0..1] of string = ('bbs', 'lfsr');

function IsBitBased(const AName: string): Boolean;
var
  i: Integer;
begin
  for i := Low(BitBased) to High(BitBased) do
    if SameText(BitBased[i], AName) then
      Exit(True);
  Result := False;
end;

procedure CheckFixture(const AName: string);
var
  Rows, Cols: TStringList;
  Path: string;
  i, j: Integer;
  Seed, Param, Expected, Actual: UInt64;
  PRNG: IPRNG;
begin
  Path := ExtractFilePath(ParamStr(0)) + '../tests/data/' + AName + '.csv';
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

      Seed := StrToUInt64(Trim(Cols[0]));
      Param := StrToUInt64(Trim(Cols[1]));
      PRNG := CreatePRNG(AName, Seed, Param);

      if IsBitBased(AName) then
      begin
        // Smoke check only -- confirm the registration runs, not its output.
        for j := 2 to Cols.Count - 1 do
          PRNG.Next;
        Continue;
      end;

      for j := 2 to Cols.Count - 1 do
      begin
        Expected := StrToUInt64(Trim(Cols[j]));
        Actual := PRNG.Next;
        if Actual <> Expected then
        begin
          Writeln(Format('provider(%s) failed: line %d (seed %d, param %d), ' +
            'step %d: expected %d, got %d', [AName, i + 1, Seed, Param, j - 1,
            Expected, Actual]));
          Halt(1);
        end;
      end;
    end;
  finally
    Rows.Free;
    Cols.Free;
  end;
end;

var
  Names: TArray<string>;
  Name: string;
  UnknownRaised: Boolean;
begin
  try
    Names := PRNGNames;
    if Length(Names) = 0 then
    begin
      Writeln('provider failed: PRNGNames returned no registrations');
      Halt(1);
    end;

    for Name in Names do
      CheckFixture(Name);

    UnknownRaised := False;
    try
      CreatePRNG('not-a-real-generator', 0, 0);
    except
      on E: Exception do
        UnknownRaised := True;
    end;
    if not UnknownRaised then
    begin
      Writeln('provider failed: CreatePRNG accepted an unregistered name');
      Halt(1);
    end;

    Writeln(Format('provider: %d registrations checked against their fixtures.',
      [Length(Names)]));
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
