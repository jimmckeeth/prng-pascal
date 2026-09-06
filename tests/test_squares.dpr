program test_squares;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.squares in '../src/prng.squares.pas',
  prng.testrunner in 'prng.testrunner.pas';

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
