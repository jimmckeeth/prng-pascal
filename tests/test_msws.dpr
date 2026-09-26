program test_msws;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.MSWS in '../src/Holon.PRNG.MSWS.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTMiddleSquareWeyl(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMiddleSquareWeyl.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('msws', MakeTMiddleSquareWeyl);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
