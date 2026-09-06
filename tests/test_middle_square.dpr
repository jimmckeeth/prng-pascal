program test_middle_square;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.middle_square in '../src/prng.middle_square.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeMiddleSquare(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TMiddleSquare.Create(ASeed, Integer(AParam));
end;

begin
  try
    RunFixture('middle_square', MakeMiddleSquare);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
