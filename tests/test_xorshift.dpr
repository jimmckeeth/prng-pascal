program test_xorshift;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.xorshift in '../src/prng.xorshift.pas',
  prng.testrunner in 'prng.testrunner.pas';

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
