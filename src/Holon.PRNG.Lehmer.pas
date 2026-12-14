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
begin
  // a * x peaks near 48271 * 2^31, comfortably inside a UInt64.
  FState := (FA * FState) mod FM;
  {$IFDEF PRNG_TRACE}TraceValue('FState := (FA * FState) mod FM;', UInt64(FState));{$ENDIF}
  Result := UInt32(FState);
  {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32(FState);', UInt64(Result));{$ENDIF}
end;

end.
