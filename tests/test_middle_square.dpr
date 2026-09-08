program test_middle_square;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.MiddleSquare in '../src/Holon.PRNG.MiddleSquare.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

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
