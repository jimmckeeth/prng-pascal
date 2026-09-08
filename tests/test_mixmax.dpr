program test_mixmax;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.MIXMAX in '../src/Holon.PRNG.MIXMAX.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTMIXMAX(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMIXMAX.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('mixmax', MakeTMIXMAX);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
