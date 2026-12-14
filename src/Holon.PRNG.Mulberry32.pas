unit Holon.PRNG.Mulberry32;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TMulberry32 }
  // Tommy Ettinger's Mulberry32: a 32-bit counter run through an avalanche of
  // multiplies and xor-shifts. The state advances by a fixed odd increment, so
  // the period is exactly 2^32 regardless of seed.
  TMulberry32 = class(TCustomPRNG)
  private
    FState: UInt32;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    property State: UInt32 read FState;
  end;

implementation

constructor TMulberry32.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetSeed(ASeed);
end;

procedure TMulberry32.SetSeed(ASeed: UInt64);
begin
  FState := UInt32(ASeed);
end;

function TMulberry32.Next: UInt32;
var
  Z: UInt32;
begin
  FState := FState + UInt32($6D2B79F5);
  {$IFDEF PRNG_TRACE}TraceValue('FState := FState + UInt32($6D2B79F5);', UInt64(FState));{$ENDIF}
  Z := FState;
  {$IFDEF PRNG_TRACE}TraceValue('Z := FState;', UInt64(Z));{$ENDIF}
  Z := (Z xor (Z shr 15)) * (Z or 1);
  {$IFDEF PRNG_TRACE}TraceValue('Z := (Z xor (Z shr 15)) * (Z or 1);', UInt64(Z));{$ENDIF}
  Z := Z xor (Z + (Z xor (Z shr 7)) * (Z or 61));
  {$IFDEF PRNG_TRACE}TraceValue('Z := Z xor (Z + (Z xor (Z shr 7)) * (Z or 61));', UInt64(Z));{$ENDIF}
  Result := Z xor (Z shr 14);
  {$IFDEF PRNG_TRACE}TraceValue('Result := Z xor (Z shr 14);', UInt64(Result));{$ENDIF}
end;

end.
