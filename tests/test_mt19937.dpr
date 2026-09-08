program test_mt19937;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.MT19937 in '../src/Holon.PRNG.MT19937.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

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
