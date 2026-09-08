program sample_bbs;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.BBS in '../src/Holon.PRNG.BBS.pas';

var
  PRNG: TBlumBlumShub;
  i: Integer;
begin
  Writeln('Blum Blum Shub PRNG Sample');
  Writeln('Seed: 4, M: 133');
  Writeln('-----------------------------------');
  
  PRNG := TBlumBlumShub.Create(4, 133);
  try
    for i := 1 to 10 do
    begin
      Writeln(Format('Random bit %2d: %d (Internal State: %d)', [i, PRNG.NextBit, PRNG.State]));
    end;
    
    Writeln;
    Writeln('Packed 32-bit Random Value: ', PRNG.Next);
  finally
    PRNG.Free;
  end;
end.
