program test_isaac;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.CSPRNG.Core in '../src/Holon.CSPRNG.Core.pas',
  Holon.CSPRNG.ISAAC in '../src/Holon.CSPRNG.ISAAC.pas',
  Holon.CSPRNG.TestRunner in 'Holon.CSPRNG.TestRunner.pas';

function MakeTISAAC(const AWords: TWordArray): TCustomCSPRNG;
var
  LSeed: TISAACSeed;
  i: Integer;
begin
  FillChar(LSeed, SizeOf(LSeed), 0);
  for i := 0 to High(AWords) do
    LSeed[i] := AWords[i];
  Result := TISAAC.Create(LSeed);
end;

begin
  try
    RunSeedWordsFixture('isaac', 8, MakeTISAAC);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
