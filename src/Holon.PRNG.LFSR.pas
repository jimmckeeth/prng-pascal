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

function TLFSR.NextBit: Byte;
begin
  Result := FState and 1;
  {$IFDEF PRNG_TRACE}TraceValue('Result := FState and 1;', UInt64(Result));{$ENDIF}
  FState := FState shr 1;
  {$IFDEF PRNG_TRACE}TraceValue('FState := FState shr 1;', UInt64(FState));{$ENDIF}
  if Result <> 0 then
    begin
      FState := FState xor FPoly;
      {$IFDEF PRNG_TRACE}TraceValue('FState := FState xor FPoly;', UInt64(FState));{$ENDIF}
    end;
end;

end.
