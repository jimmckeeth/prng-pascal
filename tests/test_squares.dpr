program test_squares;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.Squares in '../src/Holon.PRNG.Squares.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTSquares(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TSquares.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('squares', MakeTSquares);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
