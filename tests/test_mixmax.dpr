program test_mixmax;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.MIXMAX in '../src/Holon.PRNG.MIXMAX.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTMIXMAX(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMIXMAX.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('mixmax', MakeTMIXMAX);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
