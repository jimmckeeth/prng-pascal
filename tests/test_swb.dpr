program test_swb;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.swb in '../src/prng.swb.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeTSubtractWithBorrow(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TSubtractWithBorrow.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('swb', MakeTSubtractWithBorrow);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
