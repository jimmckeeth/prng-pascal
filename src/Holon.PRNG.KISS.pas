unit Holon.PRNG.KISS;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TKISS }
  // Marsaglia's KISS -- Keep It Simple, Stupid -- combines three independent
  // generators whose periods are coprime: a pair of multiply-with-carry halves
  // packed into one 32-bit word, a congruential generator, and a 3-shift
  // xorshift. Combining them lengthens the period far beyond any one part.
  TKISS = class(TCustomPRNG)
  private
    FZ, FW, FJsr, FJcong: UInt32;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
  end;

implementation

constructor TKISS.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetSeed(ASeed);
end;

procedure TKISS.SetSeed(ASeed: UInt64);
var
  S: UInt32;
begin
  S := UInt32(ASeed);
  // Each component needs its own word, and none of them may start at zero.
  FZ := SeedStep32(S);
  if FZ = 0 then FZ := 362436069;
  FW := SeedStep32(S);
  if FW = 0 then FW := 521288629;
  FJsr := SeedStep32(S);
  if FJsr = 0 then FJsr := 123456789;
  FJcong := SeedStep32(S);
end;

function TKISS.Next: UInt32;
var
  MWC: UInt32;
begin
  FZ := 36969 * (FZ and $FFFF) + (FZ shr 16);
  {$IFDEF PRNG_TRACE}TraceValue('FZ := 36969 * (FZ and $FFFF) + (FZ shr 16);', UInt64(FZ));{$ENDIF}
  FW := 18000 * (FW and $FFFF) + (FW shr 16);
  {$IFDEF PRNG_TRACE}TraceValue('FW := 18000 * (FW and $FFFF) + (FW shr 16);', UInt64(FW));{$ENDIF}
  MWC := (FZ shl 16) + FW;
  {$IFDEF PRNG_TRACE}TraceValue('MWC := (FZ shl 16) + FW;', UInt64(MWC));{$ENDIF}

  FJcong := 69069 * FJcong + 1234567;
  {$IFDEF PRNG_TRACE}TraceValue('FJcong := 69069 * FJcong + 1234567;', UInt64(FJcong));{$ENDIF}

  FJsr := FJsr xor (FJsr shl 17);
  {$IFDEF PRNG_TRACE}TraceValue('FJsr := FJsr xor (FJsr shl 17);', UInt64(FJsr));{$ENDIF}
  FJsr := FJsr xor (FJsr shr 13);
  {$IFDEF PRNG_TRACE}TraceValue('FJsr := FJsr xor (FJsr shr 13);', UInt64(FJsr));{$ENDIF}
  FJsr := FJsr xor (FJsr shl 5);
  {$IFDEF PRNG_TRACE}TraceValue('FJsr := FJsr xor (FJsr shl 5);', UInt64(FJsr));{$ENDIF}

  Result := (MWC xor FJcong) + FJsr;
  {$IFDEF PRNG_TRACE}TraceValue('Result := (MWC xor FJcong) + FJsr;', UInt64(Result));{$ENDIF}
end;

end.
