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
  E: UInt32;
begin
  E := FA - RotL32(FB, 27);
  {$IFDEF PRNG_TRACE}TraceValue('E := FA - RotL32(FB, 27);', UInt64(E));{$ENDIF}
  FA := FB xor RotL32(FC, 17);
  {$IFDEF PRNG_TRACE}TraceValue('FA := FB xor RotL32(FC, 17);', UInt64(FA));{$ENDIF}
  FB := FC + FD;
  {$IFDEF PRNG_TRACE}TraceValue('FB := FC + FD;', UInt64(FB));{$ENDIF}
  FC := FD + E;
  {$IFDEF PRNG_TRACE}TraceValue('FC := FD + E;', UInt64(FC));{$ENDIF}
  FD := E + FA;
  {$IFDEF PRNG_TRACE}TraceValue('FD := E + FA;', UInt64(FD));{$ENDIF}
  Result := FD;
  {$IFDEF PRNG_TRACE}TraceValue('Result := FD;', UInt64(Result));{$ENDIF}
end;

end.
