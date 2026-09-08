unit Holon.PRNG.AWC;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}
{$Q-}{$R-}

interface

uses
  SysUtils, Holon.PRNG.Core;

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
  T: UInt64;
begin
  // Done in 64 bits so the carry out of 32 bits is observable.
  T := UInt64(FTab[FP]) + UInt64(FTab[FQ]) + FCarry;
  FCarry := UInt32(T shr 32);
  FTab[FP] := UInt32(T);
  Result := FTab[FP];
  FP := (FP + 1) mod LagR;
  FQ := (FQ + 1) mod LagR;
end;

end.
