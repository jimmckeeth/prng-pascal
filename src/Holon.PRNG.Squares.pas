unit Holon.PRNG.Squares;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}
{$Q-}{$R-}

interface

uses
  SysUtils, Holon.PRNG.Core;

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
    // The output for an arbitrary counter value, independent of Next's cursor.
    function ValueAt(ACounter: UInt64): UInt32;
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
  X := Y;
  Z := Y + FKey;

  X := X * X + Y;
  X := (X shr 32) or (X shl 32); // round 1
  X := X * X + Z;
  X := (X shr 32) or (X shl 32); // round 2
  X := X * X + Y;
  X := (X shr 32) or (X shl 32); // round 3
  Result := UInt32((X * X + Z) shr 32); // round 4
end;

function TSquares.Next: UInt32;
begin
  Result := ValueAt(FCounter);
  Inc(FCounter);
end;

end.
