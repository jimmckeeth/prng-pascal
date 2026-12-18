program test_prng_trace;

{$APPTYPE CONSOLE}

{$I ../src/Holon.PRNG.inc}

// Build with PRNG_TRACE defined, into its own unit folder: a generator unit
// compiled without the symbol has no trace calls and fails here.

uses
  SysUtils, Holon.PRNG, Holon.PRNG.Xorshift,
  Visualization.Model in '../samples/visualization/Visualization.Model.pas';

type
  TObserver = class
    Count: Integer;
    Values: array[0..5] of UInt64;
    // The excerpt the visualizer shows; every traced statement must be in it.
    Excerpt: string;
    procedure Observe(const Code: string; Value: UInt64);
  end;

procedure TObserver.Observe(const Code: string; Value: UInt64);
begin
  if Code = '' then raise Exception.Create('Missing Pascal statement');
  if (Excerpt<>'') and (Pos(Code,Excerpt)=0) then
    raise Exception.Create('Statement not in Visualization.Code.inc (run generate_code.py): '+Code);
  if Count<=High(Values) then Values[Count] := Value;
  Inc(Count);
end;

procedure RunChecks;
var Observer: TObserver; A,B: TCustomPRNG; I,J: Integer;
    Param: UInt64; Actual: UInt32; Scale: Double;
begin
  Observer := TObserver.Create;
  Observer.Excerpt := '';  // an unset string field is nil, not '', under Oxygene
  try
    A := TXorshift.Create(1);
    try
      A.OnTrace := Observer.Observe;
      if A.Next<>270369 then raise Exception.Create('Wrong xorshift output');
      // Load, the three shifts, store, result.
      if (Observer.Count<>6) or (Observer.Values[0]<>1) or
        (Observer.Values[1]<>8193) or (Observer.Values[2]<>8193) or
        (Observer.Values[3]<>270369) or (Observer.Values[4]<>270369) or
        (Observer.Values[5]<>270369) then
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
        Observer.Excerpt := GeneratorCode(I);
        if Observer.Excerpt='' then raise Exception.Create('Missing source excerpt');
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
end;

begin
  try
    RunChecks;
  except
    on E: Exception do
    begin
      Writeln('trace failed: ', E.Message);
      Halt(1);
    end;
  end;
end.
