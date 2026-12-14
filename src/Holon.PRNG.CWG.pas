unit Holon.PRNG.CWG;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TCollatzWeyl }
  // Collatz-Weyl Generator, the 64-bit member (Dziala, 2023):
  //
  //   x = (x >> 1) * ((a += x) | 1) ^ (weyl += s);   return a >> 48 ^ x;
  //
  // The x and a substates are a chaotic non-invertible map generalising the
  // Collatz mapping -- the shift-and-odd-multiply is the "3n+1 or n/2" choice
  // made arithmetic. Chaotic maps of that kind risk falling into short cycles,
  // so a Weyl sequence is XORed in, which gives a guaranteed minimum period of
  // 2^64 no matter where the chaotic part wanders. Repeats are not expected
  // before about 2^96 outputs.
  //
  // The Weyl increment s must be odd; every odd s starts a distinct stream,
  // which is how the family is parameterised.
  TCollatzWeyl = class(TCustomPRNG)
  private
    FX, FA, FWeyl, FS: UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    // Inline, so Next (and any caller holding the concrete class) does not pay
    // a second call on top of the virtual one.
    function Next64: UInt64; inline;
    property Increment: UInt64 read FS;
  end;

implementation

constructor TCollatzWeyl.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetSeed(ASeed);
end;

procedure TCollatzWeyl.SetSeed(ASeed: UInt64);
var
  S: UInt64;
begin
  S := ASeed;
  FX := SplitMix64(S);
  FA := SplitMix64(S);
  FWeyl := SplitMix64(S);
  FS := SplitMix64(S) or 1; // the only constraint the paper places on the state
end;

function TCollatzWeyl.Next64: UInt64;
var
  XOld, A, Weyl, X: UInt64;
begin
  // Locals, stored once each: Delphi does not keep fields in registers.
  XOld := FX;
  A := FA + XOld;
  Weyl := FWeyl + FS;
  X := ((XOld shr 1) * (A or 1)) xor Weyl;
  FA := A;
  FWeyl := Weyl;
  FX := X;
  Result := (A shr 48) xor X;
end;

function TCollatzWeyl.Next: UInt32;
begin
  Result := UInt32(Next64 shr 32);
end;

end.
