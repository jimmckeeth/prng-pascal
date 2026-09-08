program test_jsf;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.JSF in '../src/Holon.PRNG.JSF.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTJSF(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TJSF.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('jsf', MakeTJSF);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
