program test_xorshiftr_plus;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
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
