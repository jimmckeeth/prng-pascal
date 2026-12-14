unit Holon.PRNG.LFSR;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

const
  // Taps 32, 22, 2, 1 -- a maximal-length degree-32 polynomial, so the register
  // cycles through all 2^32 - 1 non-zero states.
  DefaultLFSRPolynomial = UInt64($80200003);

type
  { TLFSR }
  // Galois linear-feedback shift register, shifting right: the bit shifted out
  // is the output, and when it is set the polynomial is XORed back in. A degree
  // 32 polynomial must have bit 31 set.
  TLFSR = class(TBitPRNG)
  private
    FState: UInt32;
    FPoly: UInt32;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; APoly: UInt64 = DefaultLFSRPolynomial);
    function NextBit: Byte; override;
    // Same bits as 32 NextBit calls, LSB first, without 32 virtual calls.
    function Next: UInt32; override;
    property State: UInt32 read FState;
    property Polynomial: UInt32 read FPoly;
  end;

implementation

constructor TLFSR.Create(ASeed: UInt64; APoly: UInt64);
begin
  inherited Create;
  if APoly = 0 then
    raise Exception.Create('Polynomial must be non-zero');
  FPoly := UInt32(APoly);
  SetSeed(ASeed);
end;

procedure TLFSR.SetSeed(ASeed: UInt64);
begin
  FState := UInt32(ASeed);
  // All-zero is an absorbing state: it can never leave.
  if FState = 0 then
    FState := 1;
end;

// The feedback is applied with a mask instead of a branch: -(S and 1) is all
// ones when the output bit is set and zero otherwise. The output bit is
// effectively random, so a branch on it mispredicts about half the time.

function TLFSR.NextBit: Byte;
var
  S: UInt32;
begin
  S := FState;
  {$IFDEF PRNG_TRACE}TraceValue('S := FState;', UInt64(S));{$ENDIF}
  Result := S and 1;
  {$IFDEF PRNG_TRACE}TraceValue('Result := S and 1;', UInt64(Result));{$ENDIF}
  FState := (S shr 1) xor (FPoly and UInt32(-Int32(S and 1)));
  {$IFDEF PRNG_TRACE}TraceValue('FState := (S shr 1) xor (FPoly and UInt32(-Int32(S and 1)));', UInt64(FState));{$ENDIF}
end;

function TLFSR.Next: UInt32;
var
  S, P: UInt32;
  i: Integer;
begin
  S := FState;
  {$IFDEF PRNG_TRACE}TraceValue('S := FState;', UInt64(S));{$ENDIF}
  P := FPoly;
  {$IFDEF PRNG_TRACE}TraceValue('P := FPoly;', UInt64(P));{$ENDIF}
  Result := 0;
  {$IFDEF PRNG_TRACE}TraceValue('Result := 0;', UInt64(Result));{$ENDIF}
  for i := 0 to 31 do
  begin
    Result := Result or ((S and 1) shl i);
    {$IFDEF PRNG_TRACE}TraceValue('Result := Result or ((S and 1) shl i);', UInt64(Result));{$ENDIF}
    S := (S shr 1) xor (P and UInt32(-Int32(S and 1)));
    {$IFDEF PRNG_TRACE}TraceValue('S := (S shr 1) xor (P and UInt32(-Int32(S and 1)));', UInt64(S));{$ENDIF}
  end;
  FState := S;
  {$IFDEF PRNG_TRACE}TraceValue('FState := S;', UInt64(FState));{$ENDIF}
end;

end.
