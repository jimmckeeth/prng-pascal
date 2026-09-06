program test_awc;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.awc in '../src/prng.awc.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeTAddWithCarry(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TAddWithCarry.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('awc', MakeTAddWithCarry);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
