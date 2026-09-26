program test_kiss;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.KISS in '../src/Holon.PRNG.KISS.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTKISS(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TKISS.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('kiss', MakeTKISS);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
