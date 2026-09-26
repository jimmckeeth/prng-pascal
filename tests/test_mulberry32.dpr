program test_mulberry32;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.Mulberry32 in '../src/Holon.PRNG.Mulberry32.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTMulberry32(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMulberry32.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('mulberry32', MakeTMulberry32);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
