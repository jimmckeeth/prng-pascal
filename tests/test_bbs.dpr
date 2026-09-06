program test_bbs;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.bbs in '../src/prng.bbs.pas',
  prng.testrunner in 'prng.testrunner.pas';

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
