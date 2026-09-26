program test_lfg;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.LFG in '../src/Holon.PRNG.LFG.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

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
