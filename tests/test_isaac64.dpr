program test_isaac64;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.CSPRNG.Core in '../src/Holon.CSPRNG.Core.pas',
  Holon.CSPRNG.ISAAC in '../src/Holon.CSPRNG.ISAAC.pas',
  Holon.CSPRNG.TestRunner in 'Holon.CSPRNG.TestRunner.pas';

function MakeTISAAC64(const AWords: TWordArray): TCustomCSPRNG;
var
  LSeed: TISAAC64Seed;
  i: Integer;
begin
  FillChar(LSeed, SizeOf(LSeed), 0);
  for i := 0 to High(AWords) do
    LSeed[i] := AWords[i];
  Result := TISAAC64.Create(LSeed);
end;

function SampleNext64(ACSPRNG: TCustomCSPRNG): UInt64;
begin
  Result := TISAAC64(ACSPRNG).Next64;
end;

begin
  try
    RunSeedWordsFixture('isaac64', 16, MakeTISAAC64, SampleNext64);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
