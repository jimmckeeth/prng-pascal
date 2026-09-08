program test_xoroshiro128plus;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  Holon.PRNG.Core in '../src/Holon.PRNG.Core.pas',
  Holon.PRNG.Xoroshiro128Plus in '../src/Holon.PRNG.Xoroshiro128Plus.pas',
  Holon.PRNG.TestRunner in 'Holon.PRNG.TestRunner.pas';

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
