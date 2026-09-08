program test_pcg32;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.PCG in '../src/Holon.PRNG.PCG.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTPCG32(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TPCG32.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('pcg32', MakeTPCG32);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
