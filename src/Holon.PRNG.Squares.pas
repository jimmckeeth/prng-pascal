unit Holon.PRNG.Squares;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

const
  // One of Widynski's published keys: an odd 64-bit constant with well mixed
  // nibbles. Any key of that shape works; a weak key weakens the output.
  DefaultSquaresKey = UInt64($548C9DECBCE65297);

type
  { TSquares }
  // Widynski's Squares: a counter-based generator. Nothing is carried between
  // calls except the counter -- each output is four rounds of squaring and
  // 32-bit rotation applied to counter * key, so any output can be recomputed
  // directly from its index without stepping through the ones before it.
  TSquares = class(TCustomPRNG)
  private
    FCounter: UInt64;
    FKey: UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AKey: UInt64 = DefaultSquaresKey);
    function Next: UInt32; override;
    procedure Fill(var ABuffer: array of UInt32); override;
    // The output for an arbitrary counter value, independent of Next's cursor.
    function ValueAt(ACounter: UInt64): UInt32; inline;
    property Counter: UInt64 read FCounter;
    property Key: UInt64 read FKey;
  end;

implementation

constructor TSquares.Create(ASeed: UInt64; AKey: UInt64);
begin
  inherited Create;
  if AKey = 0 then
    raise Exception.Create('Key must be non-zero');
  FKey := AKey;
  SetSeed(ASeed);
end;

procedure TSquares.SetSeed(ASeed: UInt64);
begin
  // The seed is just the starting counter; there is no state to scramble.
  FCounter := ASeed;
end;

function TSquares.ValueAt(ACounter: UInt64): UInt32;
var
  X, Y, Z: UInt64;
begin
  Y := ACounter * FKey;
  {$IFDEF PRNG_TRACE}TraceValue('Y := ACounter * FKey;', UInt64(Y));{$ENDIF}
  X := Y;
  {$IFDEF PRNG_TRACE}TraceValue('X := Y;', UInt64(X));{$ENDIF}
  Z := Y + FKey;
  {$IFDEF PRNG_TRACE}TraceValue('Z := Y + FKey;', UInt64(Z));{$ENDIF}

  X := X * X + Y;
  {$IFDEF PRNG_TRACE}TraceValue('X := X * X + Y;', UInt64(X));{$ENDIF}
  X := (X shr 32) or (X shl 32); // round 1
  {$IFDEF PRNG_TRACE}TraceValue('X := (X shr 32) or (X shl 32);', UInt64(X));{$ENDIF}
  X := X * X + Z;
  {$IFDEF PRNG_TRACE}TraceValue('X := X * X + Z;', UInt64(X));{$ENDIF}
  X := (X shr 32) or (X shl 32); // round 2
  {$IFDEF PRNG_TRACE}TraceValue('X := (X shr 32) or (X shl 32);', UInt64(X));{$ENDIF}
  X := X * X + Y;
  {$IFDEF PRNG_TRACE}TraceValue('X := X * X + Y;', UInt64(X));{$ENDIF}
  X := (X shr 32) or (X shl 32); // round 3
  {$IFDEF PRNG_TRACE}TraceValue('X := (X shr 32) or (X shl 32);', UInt64(X));{$ENDIF}
  Result := UInt32((X * X + Z) shr 32); // round 4
  {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32((X * X + Z) shr 32);', UInt64(Result));{$ENDIF}
end;

function TSquares.Next: UInt32;
begin
  Result := ValueAt(FCounter);
  {$IFDEF PRNG_TRACE}TraceValue('Result := ValueAt(FCounter);', UInt64(Result));{$ENDIF}
  Inc(FCounter);
end;

procedure TSquares.Fill(var ABuffer: array of UInt32);
var
  i: Integer;
  Ctr: UInt64;
begin
  // The same draws as repeated Next calls, with the state held in locals across
  // the loop and no per-draw virtual call.
  Ctr := FCounter;
  for i := 0 to High(ABuffer) do
  begin
    ABuffer[i] := ValueAt(Ctr);
    Inc(Ctr);
  end;
  FCounter := Ctr;
end;

end.
