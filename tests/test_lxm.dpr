program test_lxm;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.LXM in '../src/Holon.PRNG.LXM.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTLXM(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLXM.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('lxm', MakeTLXM);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
