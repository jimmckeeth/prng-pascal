program test_acorn;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.ACORN in '../src/Holon.PRNG.ACORN.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTACORN(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TACORN.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('acorn', MakeTACORN);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
