unit Holon.PRNG.MWC;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}
{$Q-}{$R-}

interface

uses
  SysUtils, Holon.PRNG.Core;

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
  FC := T shr 32;
  FX := T and $FFFFFFFF;
  Result := UInt32(FX);
end;

end.
