unit prng.middle_square;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}

interface

uses
  SysUtils;

type
  { TMiddleSquare }
  // Classic Von Neumann Middle-Square PRNG (Decimal)
  TMiddleSquare = class
  private
    FState: UInt64;
    FDigits: Integer;
    FDivisor: UInt64;
    FModulo: UInt64;
  public
    constructor Create(ASeed: UInt64; ADigits: Integer = 4);
    function Next: UInt64;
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
    
  FState := ASeed;
  FDigits := ADigits;
  FDivisor := 1;
  FModulo := 1;
  
  for i := 1 to ADigits div 2 do
    FDivisor := FDivisor * 10;
    
  for i := 1 to ADigits do
    FModulo := FModulo * 10;
end;

function TMiddleSquare.Next: UInt64;
var
  Squared: UInt64;
begin
  Squared := FState * FState;
  FState := (Squared div FDivisor) mod FModulo;
  Result := FState;
end;

end.
