unit Holon.PRNG.MSWS;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

const
  // Widynski's default. The constant should be an irregular bit pattern with
  // roughly half its bits set; the published advice is to make every hex nibble
  // distinct, so that each 4-bit field of the Weyl sequence changes every step.
  DefaultMswsKey = UInt64($B5AD4ECEDA1CE2A9);

type
  { TMiddleSquareWeyl }
  // Middle-Square Weyl Sequence (Widynski, 2017): von Neumann's 1946 method
  // rescued by adding a Weyl sequence to the square before taking the middle.
  // The Weyl term guarantees the period -- 2^64, since the counter is what
  // advances -- and stops the generator falling into the short cycles and
  // zeros that sink the original middle-square method.
  //
  //   x *= x;  x += (w += s);  return x = (x >> 32) | (x << 32);
  //
  // The final rotate is what extracts the middle: the square's low half sits in
  // the top word after it, and that is the 32 bits handed back.
  TMiddleSquareWeyl = class(TCustomPRNG)
  private
    FX, FW, FS: UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AKey: UInt64 = DefaultMswsKey);
    function Next: UInt32; override;
    property State: UInt64 read FX;
    property Weyl: UInt64 read FW;
    property Key: UInt64 read FS;
  end;

implementation

constructor TMiddleSquareWeyl.Create(ASeed: UInt64; AKey: UInt64);
begin
  inherited Create;
  FS := AKey or 1; // an even increment would not have the full period
  SetSeed(ASeed);
end;

procedure TMiddleSquareWeyl.SetSeed(ASeed: UInt64);
begin
  // The seed positions the Weyl counter, which is exactly the jump-ahead the
  // author describes: distinct w values give non-overlapping streams. Seeding x
  // instead would not, since x is squared and 0 and 2^32 square alike.
  FX := 0;
  FW := ASeed;
end;

function TMiddleSquareWeyl.Next: UInt32;
var
  X, W: UInt64;
begin
  // Locals, stored once each: Delphi does not keep fields in registers.
  W := FW + FS;
  {$IFDEF PRNG_TRACE}TraceValue('W := FW + FS;', UInt64(W));{$ENDIF}
  FW := W;
  {$IFDEF PRNG_TRACE}TraceValue('FW := W;', UInt64(FW));{$ENDIF}
  X := FX * FX + W;
  {$IFDEF PRNG_TRACE}TraceValue('X := FX * FX + W;', UInt64(X));{$ENDIF}
  X := (X shr 32) or (X shl 32);
  {$IFDEF PRNG_TRACE}TraceValue('X := (X shr 32) or (X shl 32);', UInt64(X));{$ENDIF}
  FX := X;
  {$IFDEF PRNG_TRACE}TraceValue('FX := X;', UInt64(FX));{$ENDIF}
  Result := UInt32(X);
  {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32(X);', UInt64(Result));{$ENDIF}
end;

end.
