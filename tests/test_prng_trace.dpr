program test_prng_trace;

{$I ../src/Holon.PRNG.inc}

uses
  SysUtils, Holon.PRNG, Holon.PRNG.Xorshift,
  Visualization.Model in '../samples/visualization/firemonkey/Visualization.Model.pas';

type
  TObserver = class
    Count: Integer;
    Values: array[0..3] of UInt64;
    procedure Observe(const Code: string; Value: UInt64);
  end;

procedure TObserver.Observe(const Code: string; Value: UInt64);
begin
  if Code = '' then raise Exception.Create('Missing Pascal statement');
  if Count<4 then Values[Count] := Value;
  Inc(Count);
end;

var Observer: TObserver; A,B: TCustomPRNG; I,J: Integer;
    Param: UInt64; Actual: UInt32; Scale: Double;
begin
  Observer := TObserver.Create;
  try
    A := TXorshift.Create(1);
    try
      A.OnTrace := Observer.Observe;
      if A.Next<>270369 then raise Exception.Create('Wrong xorshift output');
      if (Observer.Count<>4) or (Observer.Values[0]<>8193) or
        (Observer.Values[1]<>8193) or (Observer.Values[2]<>270369) or
        (Observer.Values[3]<>270369) then
        raise Exception.Create('Wrong xorshift intermediate trace (compile with PRNG_TRACE)');
    finally A.Free; end;
    for I := 0 to GeneratorCount-1 do
    begin
      Param := ParseUnsigned(DefaultParameter(I),'Parameter');
      A := NewGenerator(I,123456789,Param);
      B := nil;
      try
        B := NewGenerator(I,123456789,Param);
        Observer.Count := 0;
        A.OnTrace := Observer.Observe;
        Scale := OutputScale(I,Param);
        if GeneratorCode(I)='' then raise Exception.Create('Missing source excerpt');
        // Cross refill boundaries in MT19937 and the 4096-word CMWC buffer.
        for J := 1 to 5000 do
        begin
          Actual := A.Next;
          if Actual<>B.Next then raise Exception.Create('Observer changed output: '+GeneratorNames[I]);
          if Actual/Scale>=1 then raise Exception.Create('Wrong plot scale: '+GeneratorNames[I]);
        end;
        if Observer.Count=0 then raise Exception.Create('No trace events: '+GeneratorNames[I]);
        Writeln(GeneratorNames[I], ': 5000 observed outputs matched; ',Observer.Count,' trace events');
      finally B.Free; A.Free; end;
    end;
    if ParseUnsigned('$FFFFFFFFFFFFFFFF','Seed')<>High(UInt64) then
      raise Exception.Create('Hex UInt64 parsing failed');
    if ParseUnsigned('18446744073709551615','Seed')<>High(UInt64) then
      raise Exception.Create('Decimal UInt64 parsing failed');
  finally Observer.Free; end;
end.
