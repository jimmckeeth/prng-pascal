program sample_middle_square;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.MiddleSquare in '../src/Holon.PRNG.MiddleSquare.pas';

var
  PRNG: TMiddleSquare;
  i: Integer;
begin
  Writeln('Middle-Square PRNG Sample (4 digits)');
  Writeln('Seed: 1234');
  Writeln('-----------------------------------');
  
  PRNG := TMiddleSquare.Create(1234, 4);
  try
    for i := 1 to 10 do
    begin
      Writeln(Format('Random number %2d: %4.4d', [i, PRNG.Next]));
    end;
  finally
    PRNG.Free;
  end;
  
  Writeln;
  Writeln('Middle-Square PRNG Sample (6 digits)');
  Writeln('Seed: 123456');
  Writeln('-----------------------------------');
  
  PRNG := TMiddleSquare.Create(123456, 6);
  try
    for i := 1 to 10 do
    begin
      Writeln(Format('Random number %2d: %6.6d', [i, PRNG.Next]));
    end;
  finally
    PRNG.Free;
  end;
  
  Writeln;
  Writeln('Global PRNG Sample (using Middle-square as default)');
  Writeln('-----------------------------------');
  // The host application chooses which generator backs the global functions.
  // The interface reference is released when Holon.PRNG.Core finalizes.
  SetDefaultPRNG(TMiddleSquare.Create(12345678, 8));
  // Randomize uses high-res timer to set a random seed on the default PRNG
  Randomize;
  for i := 1 to 5 do
  begin
    Writeln(Format('Global Random %2d: %8.8d', [i, RandomNumber]));
  end;
end.
