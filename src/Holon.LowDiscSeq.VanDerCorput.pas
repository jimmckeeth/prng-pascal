unit Holon.LowDiscSeq.VanDerCorput;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

interface

uses
  SysUtils, Holon.LowDiscSeq.Interfaces;

// The van der Corput sequence in ABase (>= 2): the nth term reverses n's
// digits in ABase around the radix point. Base 2 gives the classic
// 1/2, 1/4, 3/4, 1/8, ... sequence. Halton's axes are van der Corput
// sequences, one per distinct prime base.
function NewVanDerCorput(ABase: Integer = 2): IQuasiRandomSequence;

implementation

type
  { TVanDerCorput }
  TVanDerCorput = class(TInterfacedObject, IQuasiRandomSequence)
  private
    FBase: Integer;
    FIndex: UInt64;
  public
    constructor Create(ABase: Integer);
    function NextSample: Double;
    function GetIndex: UInt64;
  end;

constructor TVanDerCorput.Create(ABase: Integer);
begin
  inherited Create;
  if ABase < 2 then
    raise Exception.CreateFmt('Van der Corput base must be >= 2, got %d', [ABase]);
  FBase := ABase;
  FIndex := 0;
end;

function TVanDerCorput.GetIndex: UInt64;
begin
  Result := FIndex;
end;

function TVanDerCorput.NextSample: Double;
var
  N: UInt64;
  Denom, Digit: Double;
begin
  Inc(FIndex);
  N := FIndex;
  Result := 0;
  Denom := FBase;
  // Peel off N's digits in FBase, least significant first, and place each
  // one that many places past the radix point -- a mirror image of how N
  // itself is built up from those digits.
  while N > 0 do
  begin
    Digit := N mod UInt64(FBase);
    Result := Result + Digit / Denom;
    Denom := Denom * FBase;
    N := N div UInt64(FBase);
  end;
end;

function NewVanDerCorput(ABase: Integer): IQuasiRandomSequence;
begin
  Result := TVanDerCorput.Create(ABase);
end;

end.
