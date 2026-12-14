unit Holon.PRNG.RCB;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TRandomCycleBit }
  // Random Cycle Bit generator (Cookman, 2016). Unusually for this collection
  // it operates on a bit pattern rather than on a value: each step shifts the
  // input one place left or right, feeds in a start bit, and XORs the result
  // with the unshifted input. Which direction it shifts and which bit it feeds
  // in are themselves taken from bits of the state -- positions 11 and 22 for a
  // 32-bit word -- XORed with the choices made last time, which are carried in
  // two flag bits. Three such passes are combined per output.
  //
  // A caveat worth knowing: the reference implementation writes those three
  // passes as a single C expression, and each pass mutates the flags and the
  // running last value. C does not define the order in which the operands of
  // that expression are evaluated, so the sequence is strictly speaking
  // unspecified. This unit fixes the order left to right, which is both the
  // natural reading and what GCC produces.
  TRandomCycleBit = class(TCustomPRNG)
  private
    FVal, FLast, FCount: UInt32;
    FFlags: Byte;
    FReseeds: Boolean;
    procedure Reseed(ARnd, AOffset: UInt32);
    // Not inline: they use implementation-section constants, which Delphi does
    // not allow in an interface-declared inline method. The bit helpers they
    // call are inline, which removes most of the call overhead.
    function Pass(AInVal: UInt32; ABitPos: Integer): UInt32;
    function Combine(ACount: UInt32): UInt32;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    // AReseed enables the generator's own periodic reseed, which only triggers
    // once the 32-bit call counter has wrapped.
    constructor Create(ASeed: UInt64; AReseed: UInt64 = 0);
    function Next: UInt32; override;
    property State: UInt32 read FVal;
  end;

implementation

const
  // ((sizeof(T) * 8) / 3) + 1 and twice that, for a 32-bit word.
  BitPosLeft = (32 div 3) + 1;   // 11
  BitPosStart = BitPosLeft * 2;  // 22
  SeedOffset = 10;

function GetBit32(AValue: UInt32; APos: Integer): Byte; inline;
begin
  Result := (AValue shr APos) and 1;
end;

function GetBit8(AValue: Byte; APos: Integer): Byte; inline;
begin
  Result := (AValue shr APos) and 1;
end;

function SetBit8(AValue: Byte; APos: Integer; ATo: Byte): Byte; inline;
begin
  Result := (AValue and not (Byte(1) shl APos)) or (ATo shl APos);
end;

// Shift one place in the chosen direction, feed in the start bit, XOR with the
// original. This is the "cycle bit" step the generator is named for.
function ShiftStep(AValue: UInt32; ALeft, AStartBit: Byte): UInt32; inline;
var
  Tmp: UInt32;
begin
  if ALeft <> 0 then
    Tmp := (AValue shl 1) or AStartBit
  else
    Tmp := (AValue shr 1) or (UInt32(AStartBit) shl 31);
  Result := Tmp xor AValue;
end;

constructor TRandomCycleBit.Create(ASeed: UInt64; AReseed: UInt64);
begin
  inherited Create;
  FReseeds := AReseed <> 0;
  SetSeed(ASeed);
end;

procedure TRandomCycleBit.Reseed(ARnd, AOffset: UInt32);
begin
  FCount := 0;
  FFlags := 0;
  FVal := ARnd + AOffset;
  FLast := not (ARnd - AOffset);
  if FReseeds then
    FFlags := SetBit8(FFlags, 2, 1);
end;

procedure TRandomCycleBit.SetSeed(ASeed: UInt64);
begin
  Reseed(UInt32(ASeed), SeedOffset);
end;

function TRandomCycleBit.Pass(AInVal: UInt32; ABitPos: Integer): UInt32;
var
  Left, StartBit: Byte;
begin
  // Both choices flip against the previous pass's choice, so successive passes
  // never repeat the same shift pattern.
  Left := GetBit32(FVal, (BitPosLeft + ABitPos) and 31) xor GetBit8(FFlags, 1) xor 1;
  {$IFDEF PRNG_TRACE}TraceValue('Left := GetBit32(FVal, (BitPosLeft + ABitPos) and 31) xor GetBit8(FFlags, 1) xor 1;', UInt64(Left));{$ENDIF}
  StartBit := GetBit32(FVal, (BitPosStart + ABitPos) and 31) xor GetBit8(FFlags, 0) xor 1;
  {$IFDEF PRNG_TRACE}TraceValue('StartBit := GetBit32(FVal, (BitPosStart + ABitPos) and 31) xor GetBit8(FFlags, 0) xor 1;', UInt64(StartBit));{$ENDIF}
  FFlags := SetBit8(FFlags, 1, Left);
  {$IFDEF PRNG_TRACE}TraceValue('FFlags := SetBit8(FFlags, 1, Left);', UInt64(FFlags));{$ENDIF}
  FFlags := SetBit8(FFlags, 0, StartBit);
  {$IFDEF PRNG_TRACE}TraceValue('FFlags := SetBit8(FFlags, 0, StartBit);', UInt64(FFlags));{$ENDIF}
  FLast := ShiftStep(AInVal, Left, StartBit) xor not FLast;
  {$IFDEF PRNG_TRACE}TraceValue('FLast := ShiftStep(AInVal, Left, StartBit) xor not FLast;', UInt64(FLast));{$ENDIF}
  Result := FLast;
  {$IFDEF PRNG_TRACE}TraceValue('Result := FLast;', UInt64(Result));{$ENDIF}
end;

function TRandomCycleBit.Combine(ACount: UInt32): UInt32;
var
  P0, P1, P2: UInt32;
begin
  // Order fixed left to right; see the class comment.
  P0 := Pass(FVal, 0);
  {$IFDEF PRNG_TRACE}TraceValue('P0 := Pass(FVal, 0);', UInt64(P0));{$ENDIF}
  P1 := Pass(ACount, 1);
  {$IFDEF PRNG_TRACE}TraceValue('P1 := Pass(ACount, 1);', UInt64(P1));{$ENDIF}
  P2 := Pass(FVal, 2);
  {$IFDEF PRNG_TRACE}TraceValue('P2 := Pass(FVal, 2);', UInt64(P2));{$ENDIF}
  FVal := ((P0 shl 1) * (P1 shl 1)) xor P2;
  {$IFDEF PRNG_TRACE}TraceValue('FVal := ((P0 shl 1) * (P1 shl 1)) xor P2;', UInt64(FVal));{$ENDIF}
  Result := FVal;
  {$IFDEF PRNG_TRACE}TraceValue('Result := FVal;', UInt64(Result));{$ENDIF}
end;

function TRandomCycleBit.Next: UInt32;
var
  WasGood: Boolean;
  TmpCount: UInt32;
  A, B: UInt32;
begin
  WasGood := FCount <> High(UInt32);
  Inc(FCount);
  TmpCount := FCount;
  {$IFDEF PRNG_TRACE}TraceValue('TmpCount := FCount;', UInt64(TmpCount));{$ENDIF}
  if TmpCount = 0 then
    Inc(TmpCount);
  Result := Combine(TmpCount);
  {$IFDEF PRNG_TRACE}TraceValue('Result := Combine(TmpCount);', UInt64(Result));{$ENDIF}

  // Only reachable once the counter has wrapped all the way round.
  if (not WasGood) and FReseeds then
  begin
    Inc(TmpCount);
    A := Combine(TmpCount);
    {$IFDEF PRNG_TRACE}TraceValue('A := Combine(TmpCount);', UInt64(A));{$ENDIF}
    Inc(TmpCount);
    B := Combine(TmpCount);
    {$IFDEF PRNG_TRACE}TraceValue('B := Combine(TmpCount);', UInt64(B));{$ENDIF}
    Reseed(A, B);
  end;
end;

end.
