program test_mixmax;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.mixmax in '../src/prng.mixmax.pas',
  prng.testrunner in 'prng.testrunner.pas';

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
