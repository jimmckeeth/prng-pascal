unit Holon.PRNG.JSF;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

type
  { TJSF }
  // Bob Jenkins' small noncryptographic PRNG, the 32-bit three-rotate variant.
  // Four words chase each other through rotations and additions; there is no
  // known way to predict it cheaply despite the tiny state.
  TJSF = class(TCustomPRNG)
  private
    FA, FB, FC, FD: UInt32;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; AVariant: UInt64 = 0);
    function Next: UInt32; override;
    procedure Fill(var ABuffer: array of UInt32); override;
  end;

implementation

constructor TJSF.Create(ASeed: UInt64; AVariant: UInt64);
begin
  inherited Create;
  SetSeed(ASeed);
end;

procedure TJSF.SetSeed(ASeed: UInt64);
var
  i: Integer;
begin
  FA := UInt32($F1EA5EED);
  FB := UInt32(ASeed);
  FC := UInt32(ASeed);
  FD := UInt32(ASeed);
  // Jenkins' 20 discarded rounds, which scatter a weak seed before any output.
  for i := 1 to 20 do
    Next;
end;

function TJSF.Next: UInt32;
var
  A, B, C, D, E: UInt32;
begin
  // Locals, stored once at the end: Delphi does not keep fields in registers.
  A := FA;
  {$IFDEF PRNG_TRACE}TraceValue('A := FA;', UInt64(A));{$ENDIF}
  B := FB;
  {$IFDEF PRNG_TRACE}TraceValue('B := FB;', UInt64(B));{$ENDIF}
  C := FC;
  {$IFDEF PRNG_TRACE}TraceValue('C := FC;', UInt64(C));{$ENDIF}
  D := FD;
  {$IFDEF PRNG_TRACE}TraceValue('D := FD;', UInt64(D));{$ENDIF}
  E := A - RotL32(B, 27);
  {$IFDEF PRNG_TRACE}TraceValue('E := A - RotL32(B, 27);', UInt64(E));{$ENDIF}
  A := B xor RotL32(C, 17);
  {$IFDEF PRNG_TRACE}TraceValue('A := B xor RotL32(C, 17);', UInt64(A));{$ENDIF}
  B := C + D;
  {$IFDEF PRNG_TRACE}TraceValue('B := C + D;', UInt64(B));{$ENDIF}
  C := D + E;
  {$IFDEF PRNG_TRACE}TraceValue('C := D + E;', UInt64(C));{$ENDIF}
  D := E + A;
  {$IFDEF PRNG_TRACE}TraceValue('D := E + A;', UInt64(D));{$ENDIF}
  FA := A;
  {$IFDEF PRNG_TRACE}TraceValue('FA := A;', UInt64(FA));{$ENDIF}
  FB := B;
  {$IFDEF PRNG_TRACE}TraceValue('FB := B;', UInt64(FB));{$ENDIF}
  FC := C;
  {$IFDEF PRNG_TRACE}TraceValue('FC := C;', UInt64(FC));{$ENDIF}
  FD := D;
  {$IFDEF PRNG_TRACE}TraceValue('FD := D;', UInt64(FD));{$ENDIF}
  Result := D;
  {$IFDEF PRNG_TRACE}TraceValue('Result := D;', UInt64(Result));{$ENDIF}
end;

procedure TJSF.Fill(var ABuffer: array of UInt32);
var
  i: Integer;
  A, B, C, D, E: UInt32;
begin
  // The same draws as repeated Next calls, with the state held in locals across
  // the loop and no per-draw virtual call.
  A := FA;
  B := FB;
  C := FC;
  D := FD;
  for i := 0 to High(ABuffer) do
  begin
    E := A - RotL32(B, 27);
    A := B xor RotL32(C, 17);
    B := C + D;
    C := D + E;
    D := E + A;
    ABuffer[i] := D;
  end;
  FA := A;
  FB := B;
  FC := C;
  FD := D;
end;

end.
