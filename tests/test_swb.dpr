program test_swb;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.SWB in '../src/Holon.PRNG.SWB.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTSubtractWithBorrow(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TSubtractWithBorrow.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('swb', MakeTSubtractWithBorrow);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
