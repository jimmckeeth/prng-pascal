unit Holon.PRNG;

interface

{$I Holon.PRNG.inc}

uses
  SysUtils, Classes;

type
  { TCustomPRNG }
  // Base class for every generator in this library.
  //
  // Lifetime is manual and explicit: whoever calls Create owns the instance
  // and frees it, or hands ownership to SetDefaultPRNG. There is deliberately
  // no reference counting, so an instance can never be released out from under
  // a caller that still holds it, and a generator can be passed around as a
  // plain object without a second ownership model shadowing the first.
  TCustomPRNG = class
  protected
    procedure SetSeed(ASeed: UInt64); virtual; abstract;
  public
    procedure Randomize; virtual;
    function Next: UInt32; virtual; abstract;
  end;

  { TBitPRNG }
  // Base for generators whose native output is a single bit. Descendants
  // implement NextBit; Next packs 32 of them, least significant bit first.
  TBitPRNG = class(TCustomPRNG)
  public
    function NextBit: Byte; virtual; abstract;
    function Next: UInt32; override;
  end;

// The generator backing the global Randomize and RandomNumber, or nil when the
// host application has not installed one.
function DefaultPRNG: TCustomPRNG;

// Installs APRNG as the default generator, freeing the previously installed one
// if it was owned. Ownership of APRNG transfers unless AOwnsInstance is False,
// which lets a caller install a generator whose lifetime it manages itself.
procedure SetDefaultPRNG(APRNG: TCustomPRNG; AOwnsInstance: Boolean = True);

procedure Randomize;
function RandomNumber: UInt32;

{ Primitives shared by the generators. }

// Inline: these sit in the hot loop of JSF, xoroshiro and LXM, where a call
// costs more than the rotate. FPC maps them to its ROL intrinsics.
function RotL32(X: UInt32; K: Integer): UInt32; inline;
function RotL64(X: UInt64; K: Integer): UInt64; inline;

// One SplitMix64 step. Advances AState and returns a well-mixed value, which is
// how the generators with state wider than a seed expand one seed into it:
// feeding a counter straight into xoroshiro or MIXMAX would start them in a
// low-entropy corner of their state space.
function SplitMix64(var AState: UInt64): UInt64;

// One step of the ANSI C LCG, used to fill the tables of the lagged generators.
function SeedStep32(var AState: UInt32): UInt32;

implementation

var
  GDefaultPRNG: TCustomPRNG = nil;
  GOwnsDefault: Boolean = False;

{ TCustomPRNG }

procedure TCustomPRNG.Randomize;
var
  LSeed: UInt64;
begin
  // Combine a high resolution timer with the instance address, so two
  // generators randomized within the same tick still diverge. The cast goes
  // through NativeUInt because a direct pointer-to-UInt64 cast is a size
  // mismatch, and therefore a compile error, on 32-bit targets.
  LSeed := UInt64(TThread.GetTickCount64) xor UInt64(NativeUInt(Self));
  SetSeed(LSeed);
end;

{ TBitPRNG }

function TBitPRNG.Next: UInt32;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to 31 do
    Result := Result or (UInt32(NextBit) shl i);
end;

{ Primitives }

function RotL32(X: UInt32; K: Integer): UInt32;
begin
{$IFDEF FPC}
  Result := RolDWord(X, K);
{$ELSE}
  Result := (X shl K) or (X shr (32 - K));
{$ENDIF}
end;

function RotL64(X: UInt64; K: Integer): UInt64;
begin
{$IFDEF FPC}
  Result := RolQWord(X, K);
{$ELSE}
  Result := (X shl K) or (X shr (64 - K));
{$ENDIF}
end;

function SplitMix64(var AState: UInt64): UInt64;
var
  Z: UInt64;
begin
  AState := AState + UInt64($9E3779B97F4A7C15);
  Z := AState;
  Z := (Z xor (Z shr 30)) * UInt64($BF58476D1CE4E5B9);
  Z := (Z xor (Z shr 27)) * UInt64($94D049BB133111EB);
  Result := Z xor (Z shr 31);
end;

function SeedStep32(var AState: UInt32): UInt32;
begin
  AState := UInt32(1103515245 * AState + 12345);
  Result := AState;
end;

{ Global Functions }

function DefaultPRNG: TCustomPRNG;
begin
  Result := GDefaultPRNG;
end;

procedure SetDefaultPRNG(APRNG: TCustomPRNG; AOwnsInstance: Boolean);
begin
  // Re-installing the current generator must not free it out from under itself.
  if APRNG = GDefaultPRNG then
    Exit;
  if GOwnsDefault then
    GDefaultPRNG.Free;
  GDefaultPRNG := APRNG;
  GOwnsDefault := AOwnsInstance and Assigned(APRNG);
end;

procedure Randomize;
begin
  if Assigned(GDefaultPRNG) then
    GDefaultPRNG.Randomize;
end;

function RandomNumber: UInt32;
begin
  if Assigned(GDefaultPRNG) then
    Result := GDefaultPRNG.Next
  else
    Result := 0;
end;

initialization
  // No generator is installed by default. A unit claiming the global slot as a
  // side effect of being used would make the winner depend on initialization
  // order, so the host application picks one via SetDefaultPRNG.

finalization
  SetDefaultPRNG(nil);

end.
