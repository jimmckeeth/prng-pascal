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
  Minuend, Subtrahend: UInt64;
begin
  Minuend := FTab[FQ];
  {$IFDEF PRNG_TRACE}TraceValue('Minuend := FTab[FQ];', UInt64(Minuend));{$ENDIF}
  // Widened before the compare so the borrow is decided without wrapping.
  Subtrahend := UInt64(FTab[FP]) + FBorrow;
  {$IFDEF PRNG_TRACE}TraceValue('Subtrahend := UInt64(FTab[FP]) + FBorrow;', UInt64(Subtrahend));{$ENDIF}
  if Minuend < Subtrahend then
    begin
      FBorrow := 1;
      {$IFDEF PRNG_TRACE}TraceValue('FBorrow := 1;', UInt64(FBorrow));{$ENDIF}
    end
  else
    begin
      FBorrow := 0;
      {$IFDEF PRNG_TRACE}TraceValue('FBorrow := 0;', UInt64(FBorrow));{$ENDIF}
    end;
  FTab[FP] := UInt32(Minuend - Subtrahend);
  {$IFDEF PRNG_TRACE}TraceValue('FTab[FP] := UInt32(Minuend - Subtrahend);', UInt64(FTab[FP]));{$ENDIF}
  Result := FTab[FP];
  {$IFDEF PRNG_TRACE}TraceValue('Result := FTab[FP];', UInt64(Result));{$ENDIF}
  FP := (FP + 1) mod LagR;
  {$IFDEF PRNG_TRACE}TraceValue('FP := (FP + 1) mod LagR;', UInt64(FP));{$ENDIF}
  FQ := (FQ + 1) mod LagR;
  {$IFDEF PRNG_TRACE}TraceValue('FQ := (FQ + 1) mod LagR;', UInt64(FQ));{$ENDIF}
end;

end.
