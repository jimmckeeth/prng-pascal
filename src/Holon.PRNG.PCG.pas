unit Holon.PRNG.PCG;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TPCG32 }
  // PCG's default variant -- pcg_setseq_64_xsh_rr_32 (O'Neill, 2014): a 64-bit
  // LCG advances the state, and each output permutes the *previous* state with
  // an xorshift followed by a variable rotation (XSH-RR), which is what buys
  // PCG its statistical quality over a plain LCG. AParam selects the stream:
  // two generators with different AParam values, seeded identically otherwise,
  // never produce the same sequence. Ported directly from pcg-pascal's
  // PCG_SetSeq64_Step / PCG_SetSeq64_SRandom / PCG_SetSeq64_XSH_RR_32_Random,
  // which that project verified byte-exact against O'Neill's reference C.
  TPCG32 = class(TCustomPRNG)
  private
    // A class constant rather than one in the implementation section: Delphi
    // refuses to inline an interface-declared method that uses the latter.
    const PCG_MULTIPLIER_64 = UInt64($5851F42D4C957F2D);
  private
    FState, FIncrement, FStream: UInt64;
    procedure Step; inline;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AParam: UInt64 = 0);
    function Next: UInt32; override;
    procedure Fill(var ABuffer: array of UInt32); override;
    property State: UInt64 read FState;
    property Increment: UInt64 read FIncrement;
  end;

implementation

constructor TPCG32.Create(ASeed: UInt64; AParam: UInt64);
begin
  inherited Create;
  FStream := AParam;
  SetSeed(ASeed);
end;

procedure TPCG32.Step;
begin
  FState := UInt64(FState * PCG_MULTIPLIER_64 + FIncrement);
  {$IFDEF PRNG_TRACE}TraceValue('FState := UInt64(FState * PCG_MULTIPLIER_64 + FIncrement);', UInt64(FState));{$ENDIF}
end;

procedure TPCG32.SetSeed(ASeed: UInt64);
begin
  // The increment must be odd -- forcing the stream selector's low bit on is
  // what guarantees that, for any AParam. FStream (not ASeed) is what carries
  // the chosen stream across a later Randomize, which reseeds with a fresh
  // ASeed but must not silently switch streams.
  FIncrement := (FStream shl 1) or 1;
  FState := 0;
  Step;
  FState := UInt64(FState + ASeed);
  Step;
end;

function TPCG32.Next: UInt32;
var
  OldState: UInt64;
  Rot: UInt32;
  Shifted: UInt32;
begin
  OldState := FState;
  {$IFDEF PRNG_TRACE}TraceValue('OldState := FState;', UInt64(OldState));{$ENDIF}
  Step;
  // XSH: fold the top 32 bits down over the middle via xorshift, RR: rotate
  // by the top 5 bits of the (pre-step) state. Rot can legitimately be 0, so
  // the rotation is spelled out with the same (32 - Rot) and 31 masking PCG's
  // own PCG_RotR32 uses, rather than reusing Holon.PRNG.Core's RotL32, which
  // is undefined for a 0 shift.
  Rot := UInt32(OldState shr 59);
  {$IFDEF PRNG_TRACE}TraceValue('Rot := UInt32(OldState shr 59);', UInt64(Rot));{$ENDIF}
  Shifted := UInt32(((OldState shr 18) xor OldState) shr 27);
  {$IFDEF PRNG_TRACE}TraceValue('Shifted := UInt32(((OldState shr 18) xor OldState) shr 27);', UInt64(Shifted));{$ENDIF}
  Result := (Shifted shr Rot) or (Shifted shl ((32 - Rot) and 31));
  {$IFDEF PRNG_TRACE}TraceValue('Result := (Shifted shr Rot) or (Shifted shl ((32 - Rot) and 31));', UInt64(Result));{$ENDIF}
end;

procedure TPCG32.Fill(var ABuffer: array of UInt32);
var
  i: Integer;
  S, OldState: UInt64; Inc: UInt64; Rot, Shifted: UInt32;
begin
  // The same draws as repeated Next calls, with the state held in locals across
  // the loop and no per-draw virtual call.
  S := FState;
  Inc := FIncrement;
  for i := 0 to High(ABuffer) do
  begin
    OldState := S;
    S := UInt64(S * PCG_MULTIPLIER_64 + Inc);
    Rot := UInt32(OldState shr 59);
    Shifted := UInt32(((OldState shr 18) xor OldState) shr 27);
    ABuffer[i] := (Shifted shr Rot) or (Shifted shl ((32 - Rot) and 31));
  end;
  FState := S;
end;

end.
