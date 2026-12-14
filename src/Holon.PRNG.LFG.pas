unit Holon.PRNG.LFG;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TLaggedFibonacci }
  // Additive lagged Fibonacci: x[n] := (x[n-j] + x[n-k]) mod 2^32, updated in
  // place over a circular buffer of the k most recent values. Variant 0 uses
  // the common (k, j) = (55, 24) lags, variant 1 the shorter (17, 5).
  TLaggedFibonacci = class(TCustomPRNG)
  private
    FTab: array of UInt32;
    FK, FJ, FP, FQ: Integer;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    property Lag: Integer read FK;
  end;

implementation

constructor TLaggedFibonacci.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  if AVariant = 0 then
  begin
    FK := 55;
    FJ := 24;
  end
  else
  begin
    FK := 17;
    FJ := 5;
  end;
  SetLength(FTab, FK);
  SetSeed(ASeed);
end;

procedure TLaggedFibonacci.SetSeed(ASeed: UInt64);
var
  i: Integer;
  S: UInt32;
begin
  // The lag table needs k independent words; an LCG expands the seed into them.
  S := UInt32(ASeed);
  for i := 0 to FK - 1 do
    FTab[i] := SeedStep32(S);
  FP := 0;
  FQ := FK - FJ;
end;

function TLaggedFibonacci.Next: UInt32;
var
  P, Q: Integer;
begin
  P := FP;
  {$IFDEF PRNG_TRACE}TraceValue('P := FP;', UInt64(P));{$ENDIF}
  Q := FQ;
  {$IFDEF PRNG_TRACE}TraceValue('Q := FQ;', UInt64(Q));{$ENDIF}
  Result := FTab[P] + FTab[Q];
  {$IFDEF PRNG_TRACE}TraceValue('Result := FTab[P] + FTab[Q];', UInt64(Result));{$ENDIF}
  FTab[P] := Result;
  {$IFDEF PRNG_TRACE}TraceValue('FTab[P] := Result;', UInt64(FTab[P]));{$ENDIF}
  // Wrap by compare rather than "mod FK": FK is a field, so the mod would be a
  // real division, two per call.
  Inc(P);
  if P = FK then
  begin
    P := 0;
    {$IFDEF PRNG_TRACE}TraceValue('P := 0;', UInt64(P));{$ENDIF}
  end;
  Inc(Q);
  if Q = FK then
  begin
    Q := 0;
    {$IFDEF PRNG_TRACE}TraceValue('Q := 0;', UInt64(Q));{$ENDIF}
  end;
  FP := P;
  {$IFDEF PRNG_TRACE}TraceValue('FP := P;', UInt64(FP));{$ENDIF}
  FQ := Q;
  {$IFDEF PRNG_TRACE}TraceValue('FQ := Q;', UInt64(FQ));{$ENDIF}
end;

end.
