program test_rcb;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.RCB in '../src/Holon.PRNG.RCB.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTRandomCycleBit(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TRandomCycleBit.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('rcb', MakeTRandomCycleBit);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
