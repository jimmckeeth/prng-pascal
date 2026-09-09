program test_halton;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.LowDiscSeq.Interfaces in '../src/Holon.LowDiscSeq.Interfaces.pas',
  Holon.LowDiscSeq.Core in '../src/Holon.LowDiscSeq.Core.pas',
  Holon.LowDiscSeq.VanDerCorput in '../src/Holon.LowDiscSeq.VanDerCorput.pas',
  Holon.LowDiscSeq.Halton in '../src/Holon.LowDiscSeq.Halton.pas',
  Holon.LowDiscSeq.TestRunner in 'Holon.LowDiscSeq.TestRunner.pas';

function MakeHalton(ADimensions: Integer): IQuasiRandomPointStream;
begin
  Result := NewHaltonSequence(ADimensions);
end;

begin
  try
    RunPointStreamFixture('halton', MakeHalton);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
