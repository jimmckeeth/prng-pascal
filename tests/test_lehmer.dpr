program test_lehmer;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

uses
  SysUtils,
  prng.core in '../src/prng.core.pas',
  prng.lehmer in '../src/prng.lehmer.pas',
  prng.testrunner in 'prng.testrunner.pas';

function MakeTLehmer(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TLehmer.Create(ASeed, AParam);
end;

begin
  try
    RunFixture('lehmer', MakeTLehmer);
  except
    on E: Exception do
    begin
      Writeln('Error: ', E.Message);
      Halt(1);
    end;
  end;
end.
