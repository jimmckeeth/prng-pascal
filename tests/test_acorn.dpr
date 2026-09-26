program test_acorn;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.ACORN in '../src/Holon.PRNG.ACORN.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTACORN(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TACORN.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('acorn', MakeTACORN);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
