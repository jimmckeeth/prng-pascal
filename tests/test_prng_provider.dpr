program test_prng_provider;

{$I ../src/Holon.PRNG.inc}

// Verifies Holon.PRNG.Provider's registry plumbing -- that CreatePRNG wires
// each registered name to the right class -- not the algorithms themselves,
// which are already fixture-tested by tests/test_<name>.dpr. For every name
// this reads the same tests/data/<name>.csv row and checks CreatePRNG's
// output against it. The bbs/lfsr fixtures record individual bits, so there
// each Next is checked against 32 of them, least significant bit first.

uses
  SysUtils, Classes,
  Holon.TestData in 'Holon.TestData.pas',
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.Interfaces in '../src/Holon.PRNG.Interfaces.pas',
  Holon.PRNG.Provider in '../src/Holon.PRNG.Provider.pas';

const
  // TBitPRNG-based generators: IPRNG only exposes packed Next, not NextBit, so
  // rows with fewer than 32 bits only confirm that the registration runs.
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

// IPRNG.Fill must give exactly the values repeated Next calls would, for an odd
// length that no generator's internal block size divides.
procedure CheckFill(const AName: string; ASeed, AParam: UInt64);
const
  Count = 70;
var
  A, B: IPRNG;
  Buffer: array of UInt32;
  i: Integer;
begin
  A := CreatePRNG(AName, ASeed, AParam);
  B := CreatePRNG(AName, ASeed, AParam);
  SetLength(Buffer, Count);
  A.Fill(Buffer);
  for i := 0 to Count - 1 do
    if Buffer[i] <> B.Next then
    begin
      Writeln(Format('provider(%s) failed: Fill differs from Next at index %d',
        [AName, i]));
      Halt(1);
    end;
end;

procedure CheckFixture(const AName: string);
var
  Rows, Cols: TStringList;
  Path: string;
  i, j, k, Words: Integer;
  Seed, Param, Expected, Actual: UInt64;
  PRNG: IPRNG;
begin
  Path := TestDataPath(AName + '.csv');
  Words := 0;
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
      CheckFill(AName, Seed, Param);

      if IsBitBased(AName) then
      begin
        if Cols.Count - 2 < 32 then
          PRNG.Next;
        for j := 0 to (Cols.Count - 2) div 32 - 1 do
        begin
          Expected := 0;
          for k := 0 to 31 do
            Expected := Expected or
              (StrToUInt64(Trim(Cols[2 + 32 * j + k])) shl k);
          Actual := PRNG.Next;
          if Actual <> Expected then
          begin
            Writeln(Format('provider(%s) failed: line %d, packed word %d: ' +
              'expected %d, got %d', [AName, i + 1, j + 1, Expected, Actual]));
            Halt(1);
          end;
          Inc(Words);
        end;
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
    if IsBitBased(AName) and (Words = 0) then
    begin
      Writeln(Format('provider(%s) failed: no fixture row has 32 bits', [AName]));
      Halt(1);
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
