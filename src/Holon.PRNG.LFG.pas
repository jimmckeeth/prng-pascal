unit Holon.PRNG.LFG;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}
{$Q-}{$R-}

interface

uses
  SysUtils, Holon.PRNG.Core;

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
begin
  FTab[FP] := FTab[FP] + FTab[FQ];
  Result := FTab[FP];
  FP := (FP + 1) mod FK;
  FQ := (FQ + 1) mod FK;
end;

end.
