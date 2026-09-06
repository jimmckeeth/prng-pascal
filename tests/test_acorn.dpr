program test_acorn;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.acorn in '../src/prng.acorn.pas',
  prng.testrunner in 'prng.testrunner.pas';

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
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
