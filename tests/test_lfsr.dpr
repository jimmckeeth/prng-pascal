program test_lfsr;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.lfsr in '../src/prng.lfsr.pas',
  prng.testrunner in 'prng.testrunner.pas';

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
