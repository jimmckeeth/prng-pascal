program test_jsf;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.jsf in '../src/prng.jsf.pas',
  prng.testrunner in 'prng.testrunner.pas';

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
