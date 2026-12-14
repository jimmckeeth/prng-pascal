unit Holon.PRNG.Lehmer;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TLehmer }
  // Lehmer / Park-Miller multiplicative congruential generator:
  // x[n+1] := a * x[n] mod (2^31 - 1). Variant 0 is MINSTD (a = 16807),
  // variant 1 is the revised MINSTD (a = 48271). Zero is a fixed point, so
  // SetSeed steers away from it.
  TLehmer = class(TCustomPRNG)
  private
    FState: UInt64;
    FA: UInt64;
    FM: UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    property State: UInt64 read FState;
    property Multiplier: UInt64 read FA;
  end;

implementation

const
  MersennePrime31 = UInt64(2147483647);

constructor TLehmer.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  if AVariant = 0 then
    FA := 16807
  else
    FA := 48271;
  FM := MersennePrime31;
  SetSeed(ASeed);
end;

procedure TLehmer.SetSeed(ASeed: UInt64);
begin
  FState := ASeed mod FM;
  if FState = 0 then
    FState := 1;
end;

function TLehmer.Next: UInt32;
var
  P: UInt64;
begin
  // a * x peaks near 48271 * 2^31, comfortably inside a UInt64. Reduce it mod
  // 2^31 - 1 without dividing: since 2^31 = 1 (mod M), P = hi * 2^31 + lo is
  // congruent to hi + lo, which is below 2M, so one subtraction finishes it. A
  // 64-bit division is tens of cycles, and a runtime-helper call on 32-bit x86.
  P := FA * FState;
  {$IFDEF PRNG_TRACE}TraceValue('P := FA * FState;', UInt64(P));{$ENDIF}
  P := (P and MersennePrime31) + (P shr 31);
  {$IFDEF PRNG_TRACE}TraceValue('P := (P and MersennePrime31) + (P shr 31);', UInt64(P));{$ENDIF}
  if P >= MersennePrime31 then
    Dec(P, MersennePrime31);
  FState := P;
  {$IFDEF PRNG_TRACE}TraceValue('FState := P;', UInt64(FState));{$ENDIF}
  Result := UInt32(P);
  {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32(P);', UInt64(Result));{$ENDIF}
end;

end.
