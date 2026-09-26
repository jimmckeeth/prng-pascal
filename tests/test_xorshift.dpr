program test_xorshift;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.Xorshift in '../src/Holon.PRNG.Xorshift.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTXorshift(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TXorshift.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('xorshift', MakeTXorshift);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
