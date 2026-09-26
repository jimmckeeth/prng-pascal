program test_mt19937;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.MT19937 in '../src/Holon.PRNG.MT19937.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTMersenneTwister(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMersenneTwister.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('mt19937', MakeTMersenneTwister);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
