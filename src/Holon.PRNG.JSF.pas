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
  A, B, C, D, E: UInt32;
begin
  // Locals, stored once at the end: Delphi does not keep fields in registers.
  A := FA;
  B := FB;
  C := FC;
  D := FD;
  E := A - RotL32(B, 27);
  A := B xor RotL32(C, 17);
  B := C + D;
  C := D + E;
  D := E + A;
  FA := A;
  FB := B;
  FC := C;
  FD := D;
  Result := D;
end;

end.
