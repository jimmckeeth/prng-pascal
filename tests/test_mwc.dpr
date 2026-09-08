program test_mwc;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.MWC in '../src/Holon.PRNG.MWC.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTMultiplyWithCarry(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMultiplyWithCarry.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('mwc', MakeTMultiplyWithCarry);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
