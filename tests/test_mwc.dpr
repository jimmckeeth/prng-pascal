program test_mwc;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.mwc in '../src/prng.mwc.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeTMultiplyWithCarry(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMultiplyWithCarry.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('mwc', MakeTMultiplyWithCarry);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
