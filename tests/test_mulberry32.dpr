program test_mulberry32;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.mulberry32 in '../src/prng.mulberry32.pas',
  prng.testrunner in 'prng.testrunner.pas';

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
