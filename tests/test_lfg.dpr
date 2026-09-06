program test_lfg;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.lfg in '../src/prng.lfg.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeTLaggedFibonacci(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLaggedFibonacci.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('lfg', MakeTLaggedFibonacci);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
