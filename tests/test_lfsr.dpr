program test_lfsr;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.LFSR in '../src/Holon.PRNG.LFSR.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTLFSR(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLFSR.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('lfsr', MakeTLFSR, SampleBit);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
