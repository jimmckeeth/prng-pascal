unit Holon.PRNG.SplitMix;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

const
  // The 64-bit golden ratio, the standard gamma. Any odd value works; a
  // SplittableRandom gives each split stream its own.
  DefaultSplitMixGamma = UInt64($9E3779B97F4A7C15);

type
  { TSplitMix64 }
  // SplitMix64 (Steele, Lea and Flood). The state is a plain Weyl sequence --
  // add a fixed odd gamma -- and all the quality comes from the output mixer,
  // Stafford's variant 13 of the MurmurHash3 finaliser. Because nothing feeds
  // back, the period is exactly 2^64 for every seed and the generator can be
  // jumped to any position by adding a multiple of gamma.
  //
  // The same mixer seeds the wide generators elsewhere in this library, where
  // it appears as SplitMix64 in Holon.PRNG.Core.
  TSplitMix64 = class(TCustomPRNG)
  private
    FState: UInt64;
    FGamma: UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AGamma: UInt64 = DefaultSplitMixGamma);
    function Next: UInt32; override;
    procedure Fill(var ABuffer: array of UInt32); override;
    // Inline, so Next (and any caller holding the concrete class) does not pay
    // a second call on top of the virtual one.
    function Next64: UInt64; inline;
    property State: UInt64 read FState;
    property Gamma: UInt64 read FGamma;
  end;

implementation

constructor TSplitMix64.Create(ASeed: UInt64; AGamma: UInt64);
begin
  inherited Create;
  FGamma := AGamma or 1; // an even gamma would not visit every state
  SetSeed(ASeed);
end;

procedure TSplitMix64.SetSeed(ASeed: UInt64);
begin
  FState := ASeed;
end;

function TSplitMix64.Next64: UInt64;
var
  Z: UInt64;
begin
  Z := FState + FGamma;
  {$IFDEF PRNG_TRACE}TraceValue('Z := FState + FGamma;', UInt64(Z));{$ENDIF}
  FState := Z;
  {$IFDEF PRNG_TRACE}TraceValue('FState := Z;', UInt64(FState));{$ENDIF}
  Z := (Z xor (Z shr 30)) * UInt64($BF58476D1CE4E5B9);
  {$IFDEF PRNG_TRACE}TraceValue('Z := (Z xor (Z shr 30)) * UInt64($BF58476D1CE4E5B9);', UInt64(Z));{$ENDIF}
  Z := (Z xor (Z shr 27)) * UInt64($94D049BB133111EB);
  {$IFDEF PRNG_TRACE}TraceValue('Z := (Z xor (Z shr 27)) * UInt64($94D049BB133111EB);', UInt64(Z));{$ENDIF}
  Result := Z xor (Z shr 31);
  {$IFDEF PRNG_TRACE}TraceValue('Result := Z xor (Z shr 31);', UInt64(Result));{$ENDIF}
end;

function TSplitMix64.Next: UInt32;
begin
  Result := UInt32(Next64 shr 32);
  {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32(Next64 shr 32);', UInt64(Result));{$ENDIF}
end;

procedure TSplitMix64.Fill(var ABuffer: array of UInt32);
var
  i: Integer;
  Z: UInt64; S: UInt64; G: UInt64;
begin
  // The same draws as repeated Next calls, with the state held in locals across
  // the loop and no per-draw virtual call.
  S := FState;
  G := FGamma;
  for i := 0 to High(ABuffer) do
  begin
    S := S + G;
    Z := (S xor (S shr 30)) * UInt64($BF58476D1CE4E5B9);
    Z := (Z xor (Z shr 27)) * UInt64($94D049BB133111EB);
    ABuffer[i] := UInt32((Z xor (Z shr 31)) shr 32);
  end;
  FState := S;
end;

end.
