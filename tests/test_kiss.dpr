program test_kiss;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.kiss in '../src/prng.kiss.pas',
  prng.testrunner in 'prng.testrunner.pas';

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
