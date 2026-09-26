program test_cmwc;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.CMWC in '../src/Holon.PRNG.CMWC.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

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
