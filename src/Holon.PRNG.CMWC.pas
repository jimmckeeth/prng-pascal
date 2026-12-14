unit Holon.PRNG.CMWC;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TComplementaryMWC }
  // Complementary multiply-with-carry over a 4096-word lag table, CMWC4096.
  // Each step advances one table slot and stores the complement of the
  // multiply-with-carry result, which repairs the lattice structure plain MWC
  // leaves behind. Period is about 2^131086.
  TComplementaryMWC = class(TCustomPRNG)
  private
    FQ: array of UInt32;
    FC: UInt64;
    FIndex: Integer;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
  end;

implementation

const
  CmwcR = 4096;
  CmwcA = UInt64(18782);
  CmwcB = UInt32($FFFFFFFE);

constructor TComplementaryMWC.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetLength(FQ, CmwcR);
  SetSeed(ASeed);
end;

procedure TComplementaryMWC.SetSeed(ASeed: UInt64);
var
  i: Integer;
  S: UInt32;
begin
  S := UInt32(ASeed);
  for i := 0 to CmwcR - 1 do
    FQ[i] := SeedStep32(S);
  // The carry must start below the multiplier.
  FC := 362436 mod CmwcA;
  FIndex := CmwcR - 1;
end;

function TComplementaryMWC.Next: UInt32;
var
  T: UInt64;
  X: UInt32;
begin
  FIndex := (FIndex + 1) and (CmwcR - 1);
  {$IFDEF PRNG_TRACE}TraceValue('FIndex := (FIndex + 1) and (CmwcR - 1);', UInt64(FIndex));{$ENDIF}
  T := CmwcA * FQ[FIndex] + FC;
  {$IFDEF PRNG_TRACE}TraceValue('T := CmwcA * FQ[FIndex] + FC;', UInt64(T));{$ENDIF}
  FC := T shr 32;
  {$IFDEF PRNG_TRACE}TraceValue('FC := T shr 32;', UInt64(FC));{$ENDIF}
  X := UInt32(T) + UInt32(FC);
  {$IFDEF PRNG_TRACE}TraceValue('X := UInt32(T) + UInt32(FC);', UInt64(X));{$ENDIF}
  // The fold can carry once more, which bumps both the value and the carry.
  if X < UInt32(FC) then
  begin
    Inc(X);
    Inc(FC);
  end;
  FQ[FIndex] := CmwcB - X;
  {$IFDEF PRNG_TRACE}TraceValue('FQ[FIndex] := CmwcB - X;', UInt64(FQ[FIndex]));{$ENDIF}
  Result := FQ[FIndex];
  {$IFDEF PRNG_TRACE}TraceValue('Result := FQ[FIndex];', UInt64(Result));{$ENDIF}
end;

end.
