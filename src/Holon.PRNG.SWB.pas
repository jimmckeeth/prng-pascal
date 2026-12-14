unit Holon.PRNG.SWB;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TSubtractWithBorrow }
  // Marsaglia and Zaman's subtract-with-borrow, the complement of add-with-
  // carry: x[n] := x[n-s] - x[n-r] - borrow, lags r = 24, s = 10, base 2^32.
  TSubtractWithBorrow = class(TCustomPRNG)
  private
    FTab: array of UInt32;
    FBorrow: UInt32;
    FP, FQ: Integer;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    property Borrow: UInt32 read FBorrow;
  end;

implementation

const
  LagR = 24;
  LagS = 10;

constructor TSubtractWithBorrow.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetLength(FTab, LagR);
  SetSeed(ASeed);
end;

procedure TSubtractWithBorrow.SetSeed(ASeed: UInt64);
var
  i: Integer;
  S: UInt32;
begin
  S := UInt32(ASeed);
  for i := 0 to LagR - 1 do
    FTab[i] := SeedStep32(S);
  FBorrow := 0;
  FP := 0;
  FQ := LagR - LagS;
end;

function TSubtractWithBorrow.Next: UInt32;
var
  P, Q: Integer;
  Minuend, Subtrahend, D: UInt32;
begin
  P := FP;
  {$IFDEF PRNG_TRACE}TraceValue('P := FP;', UInt64(P));{$ENDIF}
  Q := FQ;
  {$IFDEF PRNG_TRACE}TraceValue('Q := FQ;', UInt64(Q));{$ENDIF}
  Minuend := FTab[Q];
  {$IFDEF PRNG_TRACE}TraceValue('Minuend := FTab[Q];', UInt64(Minuend));{$ENDIF}
  Subtrahend := FTab[P];
  {$IFDEF PRNG_TRACE}TraceValue('Subtrahend := FTab[P];', UInt64(Subtrahend));{$ENDIF}
  // x[n-s] - x[n-r] - borrow in 32 bits. A borrow out happens when the
  // subtrahend exceeds the minuend, or when they are equal and a borrow comes
  // in (D = 0 < borrow). Same result as widening to 64 bits, which 32-bit x86
  // would do in register pairs.
  D := Minuend - Subtrahend;
  {$IFDEF PRNG_TRACE}TraceValue('D := Minuend - Subtrahend;', UInt64(D));{$ENDIF}
  Result := D - FBorrow;
  {$IFDEF PRNG_TRACE}TraceValue('Result := D - FBorrow;', UInt64(Result));{$ENDIF}
  FBorrow := UInt32(Ord((Minuend < Subtrahend) or (D < FBorrow)));
  {$IFDEF PRNG_TRACE}TraceValue('FBorrow := UInt32(Ord((Minuend < Subtrahend) or (D < FBorrow)));', UInt64(FBorrow));{$ENDIF}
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
