program test_xorshiftr_plus;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.XorshiftRPlus in '../src/Holon.PRNG.XorshiftRPlus.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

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
