unit Holon.PRNG.LCG;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG;

const
  // Presets from the survey of published LCG constants, in source order.
  LCG_ZX_SPECTRUM     = 0;   LCG_RANQD1          = 1;
  LCG_BORLAND_C       = 2;   LCG_GLIBC           = 3;
  LCG_ANSI_C          = 4;   LCG_BORLAND_DELPHI  = 5;
  LCG_TURBO_PASCAL    = 6;   LCG_MSVC            = 7;
  LCG_MS_VB6          = 8;   LCG_RTL_UNIFORM     = 9;
  LCG_CARBONLIB       = 10;  LCG_MINSTD_RAND     = 11;
  LCG_MMIX            = 12;  LCG_NEWLIB          = 13;
  LCG_MUSL            = 14;  LCG_VMS             = 15;
  LCG_JAVA            = 16;  LCG_POSIX           = 17;
  LCG_RANDOM0         = 18;  LCG_CC65_ORIGINAL   = 19;
  LCG_CC65            = 20;  LCG_RANDU           = 21;

  LCGPresetCount = 22;

type
  TLCGParams = record
    Name: string;
    A, C: UInt64;
    Modulus: UInt64;      // 0 is the sentinel for 2^64, which will not fit here
    Shift, OutBits: Integer;
  end;

const
  // Several entries are deliberate duplicates under different names: ANSI C and
  // glibc share constants, as do Turbo Pascal and Borland Delphi, and POSIX and
  // java.util.Random. They are kept separate because the sources are cited
  // separately and callers look for them by name.
  LCGPresets: array[0..LCGPresetCount - 1] of TLCGParams = (
    (Name: 'ZX81/ZX Spectrum';           A: 75; C: 0; Modulus: 65537; Shift: 0; OutBits: 32),
    (Name: 'ranqd1';                     A: 1664525; C: 1013904223; Modulus: $100000000; Shift: 0; OutBits: 32),
    (Name: 'Borland C/C++';              A: 22695477; C: 1; Modulus: $80000000; Shift: 16; OutBits: 15),
    (Name: 'glibc/GCC';                  A: 1103515245; C: 12345; Modulus: $80000000; Shift: 0; OutBits: 32),
    (Name: 'ANSI C';                     A: 1103515245; C: 12345; Modulus: $80000000; Shift: 0; OutBits: 32),
    (Name: 'Borland Delphi';             A: 134775813; C: 1; Modulus: $100000000; Shift: 0; OutBits: 32),
    (Name: 'Turbo Pascal 4.0';           A: 134775813; C: 1; Modulus: $100000000; Shift: 0; OutBits: 32),
    (Name: 'Microsoft Visual/Quick C';   A: 214013; C: 2531011; Modulus: $80000000; Shift: 16; OutBits: 15),
    (Name: 'Microsoft VB6 and earlier';  A: 1140671485; C: 12820163; Modulus: 16777216; Shift: 0; OutBits: 32),
    (Name: 'RtlUniform (Native API)';    A: 2147483629; C: 2147483587; Modulus: 2147483647; Shift: 0; OutBits: 32),
    (Name: 'Apple CarbonLib';            A: 16807; C: 0; Modulus: 2147483647; Shift: 0; OutBits: 32),
    (Name: 'C++11 minstd_rand';          A: 48271; C: 0; Modulus: 2147483647; Shift: 0; OutBits: 32),
    (Name: 'rsixfour.c (MMIX)';          A: $5851F42D4C957F2D; C: UInt64($875DD4E5E439C627); Modulus: 0; Shift: 32; OutBits: 32),
    (Name: 'Newlib';                     A: $5851F42D4C957F2D; C: 1; Modulus: UInt64($8000000000000000); Shift: 32; OutBits: 31),
    (Name: 'Musl';                       A: $5851F42D4C957F2D; C: 1; Modulus: 0; Shift: 33; OutBits: 31),
    (Name: 'VMS MTH$RANDOM';             A: 69069; C: 1; Modulus: $100000000; Shift: 0; OutBits: 32),
    (Name: 'Java java.util.Random';      A: $5DEECE66D; C: 11; Modulus: $1000000000000; Shift: 16; OutBits: 32),
    (Name: 'POSIX';                      A: $5DEECE66D; C: 11; Modulus: $1000000000000; Shift: 16; OutBits: 32),
    (Name: 'random0';                    A: 8121; C: 28411; Modulus: 134456; Shift: 0; OutBits: 32),
    (Name: 'cc65 rand (original)';       A: 16843009; C: 826366247; Modulus: $100000000; Shift: 0; OutBits: 32),
    (Name: 'cc65 rand';                  A: 16843009; C: $B3B3B3B3; Modulus: $100000000; Shift: 0; OutBits: 32),
    (Name: 'RANDU';                      A: 65539; C: 0; Modulus: $80000000; Shift: 0; OutBits: 32)
  );

type
  { TLinearCongruential }
  // x[n+1] := (a * x[n] + c) mod m, the most studied generator there is.
  //
  // Shift and OutBits model the output function rather than the recurrence:
  // the low bits of a power-of-two-modulus LCG have very short periods -- the
  // lowest bit merely alternates -- so most real libraries return a slice from
  // higher up. MSVC and Borland C return 15 bits taken from bit 16; Musl
  // returns 31 bits from bit 33; Java returns the top 32 of its 48-bit state.
  //
  // Note the Java preset is the bare recurrence. java.util.Random additionally
  // scrambles the seed on construction, so this will not reproduce that class's
  // output for a given seed.
  TLinearCongruential = class(TCustomPRNG)
  private
    FState, FA, FC, FModulus: UInt64;
    FModBits: Integer;      // 0 when the modulus is not a power of two
    FMask: UInt64;          // meaningful only when FModBits > 0
    FShift, FOutBits: Integer;
    FOutMask: UInt32;
    FName: string;
    function Reduce(AValue: UInt64): UInt64; inline;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    constructor Create(ASeed: UInt64; APreset: UInt64 = LCG_RANQD1); overload;
    // AModulus of 0 means 2^64, the one modulus that cannot be written here.
    constructor Create(ASeed, AA, AC, AModulus: UInt64;
      AShift: Integer = 0; AOutBits: Integer = 32); overload;
    function Next: UInt32; override;
    property State: UInt64 read FState;
    property Multiplier: UInt64 read FA;
    property Increment: UInt64 read FC;
    // Name of the preset, or an empty string when built from raw parameters.
    property Name: string read FName;
  end;

implementation

// Returns the exponent when AValue is a power of two, otherwise 0. AValue = 0
// stands for 2^64 and so reports 64.
function PowerOfTwoBits(AValue: UInt64): Integer;
var
  i: Integer;
begin
  if AValue = 0 then
  begin
    Result := 64;
    Exit;
  end;
  for i := 1 to 63 do
    if AValue = (UInt64(1) shl i) then
    begin
      Result := i;
      Exit;
    end;
  Result := 0;
end;

constructor TLinearCongruential.Create(ASeed: UInt64; APreset: UInt64);
begin
  if APreset >= LCGPresetCount then
    raise Exception.CreateFmt('Unknown LCG preset %d, expected 0..%d',
      [APreset, LCGPresetCount - 1]);
  Create(ASeed, LCGPresets[APreset].A, LCGPresets[APreset].C,
    LCGPresets[APreset].Modulus, LCGPresets[APreset].Shift,
    LCGPresets[APreset].OutBits);
  FName := LCGPresets[APreset].Name;
end;

constructor TLinearCongruential.Create(ASeed, AA, AC, AModulus: UInt64;
  AShift: Integer; AOutBits: Integer);
begin
  inherited Create;
  if (AOutBits < 1) or (AOutBits > 32) then
    raise Exception.Create('OutBits must be between 1 and 32');
  if (AShift < 0) or (AShift > 63) then
    raise Exception.Create('Shift must be between 0 and 63');

  FA := AA;
  FC := AC;
  FModulus := AModulus;
  FModBits := PowerOfTwoBits(AModulus);
  if FModBits >= 64 then
    FMask := High(UInt64)
  else
    FMask := (UInt64(1) shl FModBits) - 1;

  // A power-of-two modulus divides 2^64, so the natural wraparound of the
  // multiply already agrees with it and only the mask is needed. Any other
  // modulus needs a real division, and then the product must not have wrapped
  // on the way in.
  if FModBits = 0 then
  begin
    if FModulus < 2 then
      raise Exception.Create('Modulus must be at least 2');
    if (FA > 0) and ((High(UInt64) - FC) div FA < FModulus - 1) then
      raise Exception.Create(
        'a * (m - 1) + c overflows 64 bits for this non-power-of-two modulus');
  end;

  FShift := AShift;
  FOutBits := AOutBits;
  if AOutBits >= 32 then
    FOutMask := High(UInt32)
  else
    FOutMask := UInt32((UInt64(1) shl AOutBits) - 1);
  FName := '';
  SetSeed(ASeed);
end;

function TLinearCongruential.Reduce(AValue: UInt64): UInt64;
begin
  if FModBits > 0 then
    begin
      Result := AValue and FMask;
      {$IFDEF PRNG_TRACE}TraceValue('Result := AValue and FMask;', UInt64(Result));{$ENDIF}
    end
  else
    begin
      Result := AValue mod FModulus;
      {$IFDEF PRNG_TRACE}TraceValue('Result := AValue mod FModulus;', UInt64(Result));{$ENDIF}
    end;
end;

procedure TLinearCongruential.SetSeed(ASeed: UInt64);
begin
  FState := Reduce(ASeed);
  // With c = 0 this is a multiplicative generator and zero is absorbing.
  if (FC = 0) and (FState = 0) then
    FState := 1;
end;

function TLinearCongruential.Next: UInt32;
begin
  FState := Reduce(FA * FState + FC);
  {$IFDEF PRNG_TRACE}TraceValue('FState := Reduce(FA * FState + FC);', UInt64(FState));{$ENDIF}
  Result := UInt32(FState shr FShift) and FOutMask;
  {$IFDEF PRNG_TRACE}TraceValue('Result := UInt32(FState shr FShift) and FOutMask;', UInt64(Result));{$ENDIF}
end;

end.
