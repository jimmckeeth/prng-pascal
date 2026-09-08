program test_cwg;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.CWG in '../src/Holon.PRNG.CWG.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTCollatzWeyl(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TCollatzWeyl.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('cwg', MakeTCollatzWeyl);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
