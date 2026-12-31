unit Holon.PRNG.MWC;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TMultiplyWithCarry }
  // Multiply-with-carry: form the 64-bit product a * x + c, keep the low half
  // as the new x and the high half as the new carry. Marsaglia's a = 4294957665
  // gives a period near 2^63.
  TMultiplyWithCarry = class(TCustomPRNG)
  private
    FX, FC, FA: UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AMultiplier: UInt64 = 4294957665);
    function Next: UInt32; override;
    procedure Fill(var ABuffer: array of UInt32); override;
    property Multiplier: UInt64 read FA;
  end;

implementation

constructor TMultiplyWithCarry.Create(ASeed: UInt64; AMultiplier: UInt64);
begin
  inherited Create;
  if (AMultiplier = 0) or (AMultiplier > High(UInt32)) then
    raise Exception.Create('Multiplier must be a non-zero 32-bit value');
  FA := AMultiplier;
  SetSeed(ASeed);
end;

procedure TMultiplyWithCarry.SetSeed(ASeed: UInt64);
begin
  // The two halves of the seed become the state and the carry; neither may be
  // zero, or the generator collapses.
  FX := ASeed and $FFFFFFFF;
  if FX = 0 then
    FX := 1;
  FC := (ASeed shr 32) and $FFFFFFFF;
  if FC = 0 then
    FC := 1;
end;

function TMultiplyWithCarry.Next: UInt32;
var
  T: UInt64;
begin
  // a * x + c peaks just inside a UInt64 for a 32-bit multiplier and carry.
  T := FA * FX + FC;
  {$IFDEF PRNG_TRACE}TraceValue('T := FA * FX + FC;', UInt64(T));{$ENDIF}
  FC := T shr 32;
  {$IFDEF PRNG_TRACE}TraceValue('FC := T shr 32;', UInt64(FC));{$ENDIF}
  FX := T and $FFFFFFFF;
  {$IFDEF PRNG_TRACE}TraceValue('FX := T and $FFFFFFFF;', UInt64(FX));{$ENDIF}
  Result := UInt32(FX);
  {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32(FX);', UInt64(Result));{$ENDIF}
end;

procedure TMultiplyWithCarry.Fill(var ABuffer: array of UInt32);
var
  i: Integer;
  T, C, A, X: UInt64;
begin
  // The same draws as repeated Next calls, with the state held in locals across
  // the loop and no per-draw virtual call.
  A := FA;
  X := FX;
  C := FC;
  for i := 0 to High(ABuffer) do
  begin
    T := A * X + C;
    C := T shr 32;
    X := T and $FFFFFFFF;
    ABuffer[i] := UInt32(X);
  end;
  FX := X;
  FC := C;
end;

end.
