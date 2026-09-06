program test_mt19937;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.mt19937 in '../src/prng.mt19937.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeTMersenneTwister(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMersenneTwister.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('mt19937', MakeTMersenneTwister);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
