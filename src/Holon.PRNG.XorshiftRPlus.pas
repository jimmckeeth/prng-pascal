unit Holon.PRNG.XorshiftRPlus;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TXorshiftRPlus }
  // xorshiftR+ (Cabuk, Aydin and Dalkilic, 2017), where the R stands for
  // reduced. It is xorshift128+ with step c cut down from x ^= y ^ (y >> 26)
  // to x ^= y, which drops a shift and a xor per number. This is the paper's
  // variation 3 -- of their three candidates it is the one they named
  // xorshiftR+, storing x + y but returning x, which passed TestU01 and the
  // NIST suite outright while costing the same as variation 1.
  //
  // Note the base is the earlier xorshift128+ with shifts (23, 17), not the
  // (23, 18, 5) formulation. Making every shift right instead is tempting given
  // the name, but that matrix is singular: bits could then only migrate
  // downwards, the top of the state would decay to a constant, and some output
  // bits would stick at 0 forever.
  TXorshiftRPlus = class(TCustomPRNG)
  private
    FS0, FS1: UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    // Inline, so Next (and any caller holding the concrete class) does not pay
    // a second call on top of the virtual one.
    function Next64: UInt64; inline;
  end;

implementation

constructor TXorshiftRPlus.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetSeed(ASeed);
end;

procedure TXorshiftRPlus.SetSeed(ASeed: UInt64);
var
  S: UInt64;
begin
  S := ASeed;
  FS0 := SplitMix64(S);
  FS1 := SplitMix64(S);
  if (FS0 or FS1) = 0 then
    FS0 := 1;
end;

function TXorshiftRPlus.Next64: UInt64;
var
  X, Y: UInt64;
begin
  X := FS0;
  Y := FS1;
  FS0 := Y;
  X := X xor (X shl 23);   // a
  X := X xor (X shr 17);   // b
  X := X xor Y;            // c, reduced from x ^= y ^ (y >> 26)
  FS1 := X + Y;
  Result := X;
end;

function TXorshiftRPlus.Next: UInt32;
begin
  Result := UInt32(Next64 shr 32);
end;

end.
