program test_xorshift;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.Xorshift in '../src/Holon.PRNG.Xorshift.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

function MakeTXorshift(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TXorshift.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('xorshift', MakeTXorshift);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
