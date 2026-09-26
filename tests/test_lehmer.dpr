program test_lehmer;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.Lehmer in '../src/Holon.PRNG.Lehmer.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTLehmer(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLehmer.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('lehmer', MakeTLehmer);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
