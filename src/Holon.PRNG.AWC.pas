unit Holon.PRNG.AWC;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TAddWithCarry }
  // Marsaglia and Zaman's add-with-carry: x[n] := x[n-r] + x[n-s] + carry, over
  // a circular buffer of the r most recent words, with the carry fed into the
  // next step. Lags are r = 24, s = 10, base 2^32.
  TAddWithCarry = class(TCustomPRNG)
  private
    FTab: array of UInt32;
    FCarry: UInt32;
    FP, FQ: Integer;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    property Carry: UInt32 read FCarry;
  end;

implementation

const
  LagR = 24;
  LagS = 10;

constructor TAddWithCarry.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetLength(FTab, LagR);
  SetSeed(ASeed);
end;

procedure TAddWithCarry.SetSeed(ASeed: UInt64);
var
  i: Integer;
  S: UInt32;
begin
  S := UInt32(ASeed);
  for i := 0 to LagR - 1 do
    FTab[i] := SeedStep32(S);
  FCarry := 0;
  FP := 0;
  FQ := LagR - LagS;
end;

function TAddWithCarry.Next: UInt32;
var
  P, Q: Integer;
  A, S: UInt32;
  C: UInt32;
begin
  P := FP;
  {$IFDEF PRNG_TRACE}TraceValue('P := FP;', UInt64(P));{$ENDIF}
  Q := FQ;
  {$IFDEF PRNG_TRACE}TraceValue('Q := FQ;', UInt64(Q));{$ENDIF}
  // The sum x[n-s] + x[n-r] + carry in 32-bit halves, with the carry out of 32
  // bits detected by wraparound: a 32-bit sum is below an operand exactly when
  // it wrapped. At most one of the two additions can wrap, since the first one
  // wrapping leaves S <= 2^32 - 2. Avoids 64-bit arithmetic, which 32-bit x86
  // does in register pairs.
  A := FTab[P];
  {$IFDEF PRNG_TRACE}TraceValue('A := FTab[P];', UInt64(A));{$ENDIF}
  S := A + FTab[Q];
  {$IFDEF PRNG_TRACE}TraceValue('S := A + FTab[Q];', UInt64(S));{$ENDIF}
  C := UInt32(Ord(S < A));
  {$IFDEF PRNG_TRACE}TraceValue('C := UInt32(Ord(S < A));', UInt64(C));{$ENDIF}
  Result := S + FCarry;
  {$IFDEF PRNG_TRACE}TraceValue('Result := S + FCarry;', UInt64(Result));{$ENDIF}
  C := C + UInt32(Ord(Result < S));
  {$IFDEF PRNG_TRACE}TraceValue('C := C + UInt32(Ord(Result < S));', UInt64(C));{$ENDIF}
  FCarry := C;
  {$IFDEF PRNG_TRACE}TraceValue('FCarry := C;', UInt64(FCarry));{$ENDIF}
  FTab[P] := Result;
  {$IFDEF PRNG_TRACE}TraceValue('FTab[P] := Result;', UInt64(FTab[P]));{$ENDIF}
  Inc(P);
  if P = LagR then
  begin
    P := 0;
    {$IFDEF PRNG_TRACE}TraceValue('P := 0;', UInt64(P));{$ENDIF}
  end;
  Inc(Q);
  if Q = LagR then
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
