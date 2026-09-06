unit prng.lcg;

{$IFDEF FPC}
  {$MODE DELPHI}
{$ENDIF}
{$Q-}{$R-}

interface

uses
  SysUtils, prng.core;

type
  { TLinearCongruential }
  // x[n+1] := (a * x[n] + c) mod m. The preset constructor selects one of the
  // widely deployed parameter sets; the full constructor takes any of them.
  // AShift discards low bits on output, which is how MSVC's rand() is defined.
  TLinearCongruential = class(TCustomPRNG)
  private
    FState, FA, FC, FM: UInt64;
    FShift: Integer;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    // 0: Numerical Recipes  1: ANSI C / glibc TYPE_0  2: MSVC rand()
    constructor Create(ASeed: UInt64; APreset: UInt64 = 0); overload;
    constructor Create(ASeed, AA, AC, AM: UInt64; AShift: Integer = 0); overload;
    function Next: UInt32; override;
    property State: UInt64 read FState;
  end;

implementation

constructor TLinearCongruential.Create(ASeed: UInt64; APreset: UInt64);
begin
  case APreset of
    0: Create(ASeed, 1664525, 1013904223, UInt64(1) shl 32, 0);
    1: Create(ASeed, 1103515245, 12345, UInt64(1) shl 31, 0);
    2: Create(ASeed, 214013, 2531011, UInt64(1) shl 32, 16);
  else
    raise Exception.CreateFmt('Unknown LCG preset %d', [APreset]);
  end;
end;

constructor TLinearCongruential.Create(ASeed, AA, AC, AM: UInt64; AShift: Integer);
begin
  inherited Create;
  if AM = 0 then
    raise Exception.Create('Modulus must be non-zero');
  FA := AA;
  FC := AC;
  FM := AM;
  FShift := AShift;
  SetSeed(ASeed);
end;

procedure TLinearCongruential.SetSeed(ASeed: UInt64);
begin
  FState := ASeed mod FM;
end;

function TLinearCongruential.Next: UInt32;
begin
  FState := (FA * FState + FC) mod FM;
  if FShift > 0 then
    // MSVC returns 15 bits taken from the middle of the state; the low bits of
    // a power-of-two LCG have very short periods.
    Result := UInt32((FState shr FShift) and $7FFF)
  else
    Result := UInt32(FState);
end;

end.
