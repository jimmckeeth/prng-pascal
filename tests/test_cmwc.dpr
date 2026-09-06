program test_cmwc;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.cmwc in '../src/prng.cmwc.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeTComplementaryMWC(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TComplementaryMWC.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('cmwc', MakeTComplementaryMWC);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
