program test_awc;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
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
