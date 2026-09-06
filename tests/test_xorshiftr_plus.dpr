program test_xorshiftr_plus;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.xorshiftr_plus in '../src/prng.xorshiftr_plus.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeTXorshiftRPlus(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TXorshiftRPlus.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('xorshiftr_plus', MakeTXorshiftRPlus);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
