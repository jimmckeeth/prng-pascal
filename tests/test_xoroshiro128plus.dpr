program test_xoroshiro128plus;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.xoroshiro128plus in '../src/prng.xoroshiro128plus.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeTXoroshiro128Plus(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TXoroshiro128Plus.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('xoroshiro128plus', MakeTXoroshiro128Plus);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
