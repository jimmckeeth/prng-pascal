program test_bbs;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils,
  Holon.PRNG in '../src/Holon.PRNG.pas',
  Holon.PRNG.BBS in '../src/Holon.PRNG.BBS.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeBlumBlumShub(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TBlumBlumShub.Create(ASeed, AParam);
end;

begin
  try
    // The fixture records single bits, which is what BBS natively produces.
    RunFixture('bbs', MakeBlumBlumShub, SampleBit);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
