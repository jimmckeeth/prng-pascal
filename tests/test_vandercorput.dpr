program test_vandercorput;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.LowDiscSeq.Interfaces in '../src/Holon.LowDiscSeq.Interfaces.pas',
  Holon.LowDiscSeq.VanDerCorput in '../src/Holon.LowDiscSeq.VanDerCorput.pas',
  Holon.LowDiscSeq.TestRunner in 'Holon.LowDiscSeq.TestRunner.pas';

function MakeVanDerCorput(ABase: Integer): IQuasiRandomSequence;
begin
  Result := NewVanDerCorput(ABase);
end;

begin
  try
    RunAxisFixture('vandercorput', MakeVanDerCorput);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
