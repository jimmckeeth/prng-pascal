unit Holon.PRNG;

interface

{$I Holon.PRNG.inc}

uses
  SysUtils, Classes, Holon.PRNG.Interfaces;

type
  // Optional observation of executed Object Pascal statements. Calls are compiled
  // only with PRNG_TRACE; leave the event nil outside a step trace.
  TPRNGTraceEvent = procedure(const ACode: string; AValue: UInt64) of object;

  { TCustomPRNG }
  // Base class for every generator in this library. Implements IPRNG via true
  // TInterfacedObject refcounting -- see Holon.PRNG.Interfaces and CLAUDE.md's
  // Architecture section for why that's safe alongside the manual lifetime
  // below: whoever calls Create still owns the instance and frees it (or hands
  // ownership to SetDefaultPRNG) as long as it's never also assigned to an
  // interface-typed variable, which is what keeps the refcount inert for every
  // directly-constructed generator. Only Holon.PRNG.Provider-vended instances
  // are held as IPRNG, and those are never manually freed.
  TCustomPRNG = class abstract(TInterfacedObject, IPRNG)
  private
    FOnTrace: TPRNGTraceEvent;
  protected
    procedure TraceValue(const ACode: string; AValue: UInt64);
    procedure SetSeed(ASeed: UInt64); virtual; abstract;
  public
    property OnTrace: TPRNGTraceEvent read FOnTrace write FOnTrace;
    procedure Randomize; virtual;
    function Next: UInt32; virtual; abstract;
    // Default: Next in a loop (a virtual call per draw, no interface dispatch).
    // A generator may override it with a loop over its own state.
    procedure Fill(var ABuffer: array of UInt32); virtual;
  end;

  { TBitPRNG }
  // Base for generators whose native output is a single bit. Descendants
  // implement NextBit; Next packs 32 of them, least significant bit first.
  TBitPRNG = class abstract(TCustomPRNG)
  public
    function NextBit: Byte; virtual; abstract;
    function Next: UInt32; override;
  end;

// The generator backing the global Randomize and RandomNumber, or nil when the
// host application has not installed one.
function DefaultPRNG: IPRNG;

// Installs APRNG as the default generator. Lifetime is interface-managed: the
// previously installed generator (if any) is released as soon as nothing else
// references it, with no separate ownership flag to get wrong.
procedure SetDefaultPRNG(APRNG: IPRNG);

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
  GDefaultPRNG: IPRNG = nil;

{ TCustomPRNG }

procedure TCustomPRNG.TraceValue(const ACode: string; AValue: UInt64);
begin
  if Assigned(FOnTrace) then
    FOnTrace(ACode, AValue);
end;

procedure TCustomPRNG.Fill(var ABuffer: array of UInt32);
var
  i: Integer;
begin
  for i := 0 to High(ABuffer) do
    ABuffer[i] := Next;
end;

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
  {$IFDEF PRNG_TRACE}TraceValue('Result := 0;', UInt64(Result));{$ENDIF}
  for i := 0 to 31 do
    begin
      Result := Result or (UInt32(NextBit) shl i);
      {$IFDEF PRNG_TRACE}TraceValue('Result := Result or (UInt32(NextBit) shl i);', UInt64(Result));{$ENDIF}
    end;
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

function DefaultPRNG: IPRNG;
begin
  Result := GDefaultPRNG;
end;

procedure SetDefaultPRNG(APRNG: IPRNG);
begin
  GDefaultPRNG := APRNG;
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
