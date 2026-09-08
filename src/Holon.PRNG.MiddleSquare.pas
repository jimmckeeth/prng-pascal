unit Holon.PRNG.MiddleSquare;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

interface

uses
  SysUtils, Holon.PRNG.Core;

type
  { TMiddleSquare }
  // Classic Von Neumann Middle-Square PRNG (Decimal)
  TMiddleSquare = class(TCustomPRNG)
  private
    FState: UInt64;
    FDigits: Integer;
    FDivisor: UInt64;
    FModulo: UInt64;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; ADigits: Integer = 4);
    function Next: UInt32; override;
    property State: UInt64 read FState;
  end;

implementation

{ TMiddleSquare }

constructor TMiddleSquare.Create(ASeed: UInt64; ADigits: Integer);
var
  i: Integer;
begin
  if (ADigits mod 2 <> 0) or (ADigits <= 0) or (ADigits > 8) then
    raise Exception.Create('Digits must be an even number between 2 and 8');
    
  FDigits := ADigits;
  FDivisor := 1;
  FModulo := 1;
  
  for i := 1 to ADigits div 2 do
    FDivisor := FDivisor * 10;
    
  for i := 1 to ADigits do
    FModulo := FModulo * 10;
    
  SetSeed(ASeed);
end;

procedure TMiddleSquare.SetSeed(ASeed: UInt64);
begin
  // Reduce into the digit domain. The constructor caps ADigits at 8 precisely
  // so that FState * FState fits in a UInt64; without this reduction a larger
  // seed -- notably the 64-bit value Randomize produces -- escapes that cap and
  // the first Next silently wraps instead of squaring.
  FState := ASeed mod FModulo;
end;

function TMiddleSquare.Next: UInt32;
var
  Squared: UInt64;
begin
  Squared := FState * FState;
  FState := (Squared div FDivisor) mod FModulo;
  Result := UInt32(FState);
end;

end.
