program test_awc;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.AWC in '../src/Holon.PRNG.AWC.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTAddWithCarry(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TAddWithCarry.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('awc', MakeTAddWithCarry);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
