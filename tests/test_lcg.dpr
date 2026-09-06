program test_lcg;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.lcg in '../src/prng.lcg.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeTLinearCongruential(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLinearCongruential.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('lcg', MakeTLinearCongruential);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
