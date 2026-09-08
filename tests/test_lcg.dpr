program test_lcg;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.LCG in '../src/Holon.PRNG.LCG.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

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
