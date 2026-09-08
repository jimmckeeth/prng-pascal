program test_splitmix;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.SplitMix in '../src/Holon.PRNG.SplitMix.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTSplitMix64(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TSplitMix64.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('splitmix', MakeTSplitMix64);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
