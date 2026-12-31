unit Holon.PRNG.Bench.Subjects;

{$I Holon.PRNG.Bench.inc}

// What gets benchmarked. A TBenchSubject wraps one generator configuration and
// knows how to run a tight loop of N draws on it; TBenchCatalog owns the full
// list. Nothing here prints or times anything, so a GUI can bind checkboxes to
// the catalog and hand it to the engine exactly as the console program does.

interface

uses
  SysUtils, Holon.PRNG, Holon.CSPRNG.Core;

type
  // What one measurement exercises:
  //   bkNext32  N calls returning 32 bits (TCustomPRNG.Next and equivalents)
  //   bkNext64  N calls returning 64 bits, only where the generator has them
  //   bkInit    construct + seed + first draw + free, N times: start-up cost,
  //             which dominates when generators are created per task
  TBenchKind = (bkNext32, bkNext64, bkInit);
  TBenchKinds = set of TBenchKind;

  // Where a subject comes from, which is also how reports group them.
  TBenchGroup = (bgBaseline, bgRTL, bgLibrary, bgCSPRNG, bgPCGPascal);

  { TBenchSubject }
  TBenchSubject = class abstract
  private
    FName: string;
    FVariant: string;
    FSource: string;
    FNote: string;
    FYear: Integer;
    FGroup: TBenchGroup;
    FKinds: TBenchKinds;
    FCanonical: Boolean;
    FEnabled: Boolean;
  protected
    // Each returns a fold of every value drawn, so the loop cannot be optimized
    // away and the result can be sanity checked. ACount is always >= 1.
    function DoNext32(ACount: Int64): UInt64; virtual; abstract;
    function DoNext64(ACount: Int64): UInt64; virtual;
    function DoInit(ACount: Int64; ASeed: UInt64): UInt64; virtual; abstract;
  public
    constructor Create(AYear: Integer; const AName, AVariant, ASource: string;
      AGroup: TBenchGroup; AKinds: TBenchKinds; ACanonical: Boolean;
      const ANote: string = '');

    // Builds (or reseeds) the instance the Next loops draw from. Must be
    // called before Run with bkNext32/bkNext64, and paired with Release.
    procedure Prepare(ASeed: UInt64); virtual;
    procedure Release; virtual;

    // Runs ACount operations of AKind and returns the fold of the outputs.
    function Run(AKind: TBenchKind; ACount: Int64; ASeed: UInt64): UInt64;
    function Supports(AKind: TBenchKind): Boolean;
    function DisplayName: string;

    property Year: Integer read FYear;          // 0 for the baseline
    property Name: string read FName;
    property Variant: string read FVariant;     // '' for the default configuration
    property Source: string read FSource;       // class or routine measured
    property Note: string read FNote;           // caveat for reports, e.g. output width
    property Group: TBenchGroup read FGroup;
    property Kinds: TBenchKinds read FKinds;
    // Canonical subjects are the default selection: one per generator, the
    // same configurations samples/algos/sample_all shows. The rest are variants.
    property Canonical: Boolean read FCanonical;
    property Enabled: Boolean read FEnabled write FEnabled;
  end;

  TPRNGFactory = function(ASeed, AParam: UInt64): TCustomPRNG;
  TNext64Loop = function(APRNG: TCustomPRNG; ACount: Int64): UInt64;

  { TPRNGSubject }
  // Any TCustomPRNG descendant. Next is called through the virtual method,
  // which is how library users actually reach it, so the baseline subject (a
  // generator that only counts) shows how much of each figure is call overhead.
  TPRNGSubject = class(TBenchSubject)
  private
    FFactory: TPRNGFactory;
    FParam: UInt64;
    FNext64: TNext64Loop;
    FInstance: TCustomPRNG;
  protected
    function DoNext32(ACount: Int64): UInt64; override;
    function DoNext64(ACount: Int64): UInt64; override;
    function DoInit(ACount: Int64; ASeed: UInt64): UInt64; override;
  public
    constructor Create(AYear: Integer; const AName, AVariant, ASource: string;
      AGroup: TBenchGroup; ACanonical: Boolean; AFactory: TPRNGFactory;
      AParam: UInt64; ANext64: TNext64Loop = nil; const ANote: string = '');
    destructor Destroy; override;
    procedure Prepare(ASeed: UInt64); override;
    procedure Release; override;
  end;

  TCSPRNGFactory = function(ASeed: UInt64): TCustomCSPRNG;
  TCSPRNGNext64Loop = function(ACSPRNG: TCustomCSPRNG; ACount: Int64): UInt64;

  { TCSPRNGSubject }
  // Any TCustomCSPRNG descendant: a separate hierarchy from TCustomPRNG, so it
  // needs its own adapter, but the loops are the same and Next is reached
  // through the same kind of virtual call. Seeding goes through each class's
  // UInt64 convenience constructor.
  TCSPRNGSubject = class(TBenchSubject)
  private
    FFactory: TCSPRNGFactory;
    FNext64: TCSPRNGNext64Loop;
    FInstance: TCustomCSPRNG;
  protected
    function DoNext32(ACount: Int64): UInt64; override;
    function DoNext64(ACount: Int64): UInt64; override;
    function DoInit(ACount: Int64; ASeed: UInt64): UInt64; override;
  public
    constructor Create(AYear: Integer; const AName, AVariant, ASource: string;
      ACanonical: Boolean; AFactory: TCSPRNGFactory;
      ANext64: TCSPRNGNext64Loop = nil; const ANote: string = '');
    destructor Destroy; override;
    procedure Prepare(ASeed: UInt64); override;
    procedure Release; override;
  end;

  { TBenchCatalog }
  // Owns every subject. Create registers the full list; the Select* methods
  // only flip Enabled, so a front end can offer presets and then let the user
  // adjust individual entries.
  TBenchCatalog = class
  private
    FItems: array of TBenchSubject;
    function GetCount: Integer;
    function GetItem(AIndex: Integer): TBenchSubject;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Add(ASubject: TBenchSubject);
    procedure SelectCanonical;
    procedure SelectAll;
    procedure SelectNone;
    // Case-insensitive substring match against DisplayName, Source and group
    // name; returns how many subjects matched. AEnable chooses on or off.
    function SelectMatching(const AText: string; AEnable: Boolean): Integer;
    function EnabledCount: Integer;
    property Count: Integer read GetCount;
    property Items[AIndex: Integer]: TBenchSubject read GetItem; default;
  end;

const
  BenchKindNames: array[TBenchKind] of string = ('next32', 'next64', 'init');
  BenchKindTitles: array[TBenchKind] of string =
    ('Next (32-bit)', 'Next64 (64-bit)', 'Init (create+seed+draw+free)');
  BenchGroupNames: array[TBenchGroup] of string =
    ('Baseline', 'RTL', 'Holon.PRNG', 'Holon.CSPRNG', 'pcg-pascal');
  // Bytes of output per operation, for MB/s; init produces none worth counting.
  BenchKindBytes: array[TBenchKind] of Integer = (4, 8, 0);

// Every subject this build knows about, in roughly chronological order.
procedure RegisterAllSubjects(ACatalog: TBenchCatalog);

implementation

uses
  Holon.PRNG.MiddleSquare,
  Holon.PRNG.BBS,
  Holon.PRNG.Lehmer,
  Holon.PRNG.LCG,
  Holon.PRNG.LFG,
  Holon.PRNG.LFSR,
  Holon.PRNG.ACORN,
  Holon.PRNG.MIXMAX,
  Holon.PRNG.AWC,
  Holon.PRNG.SWB,
  Holon.PRNG.KISS,
  Holon.PRNG.MWC,
  Holon.PRNG.MT19937,
  Holon.PRNG.CMWC,
  Holon.PRNG.Xorshift,
  Holon.PRNG.JSF,
  Holon.PRNG.Mulberry32,
  Holon.PRNG.XorshiftRPlus,
  Holon.PRNG.Xoroshiro128Plus,
  Holon.PRNG.Squares,
  Holon.PRNG.SplitMix,
  Holon.PRNG.PCG,
  Holon.PRNG.MSWS,
  Holon.PRNG.RCB,
  Holon.PRNG.LXM,
  Holon.PRNG.CWG,
  Holon.CSPRNG.ISAAC
{$IFDEF BENCH_PCG_PASCAL}
  , PCG.Variants
{$ENDIF}
  ;

{ TBenchSubject }

constructor TBenchSubject.Create(AYear: Integer; const AName, AVariant,
  ASource: string; AGroup: TBenchGroup; AKinds: TBenchKinds;
  ACanonical: Boolean; const ANote: string);
begin
  inherited Create;
  FYear := AYear;
  FName := AName;
  FVariant := AVariant;
  FSource := ASource;
  FGroup := AGroup;
  FKinds := AKinds;
  FCanonical := ACanonical;
  FEnabled := ACanonical;
  FNote := ANote;
end;

function TBenchSubject.DoNext64(ACount: Int64): UInt64;
begin
  raise ENotSupportedException.CreateFmt('%s has no 64-bit output', [DisplayName]);
end;

procedure TBenchSubject.Prepare(ASeed: UInt64);
begin
end;

procedure TBenchSubject.Release;
begin
end;

function TBenchSubject.Run(AKind: TBenchKind; ACount: Int64; ASeed: UInt64): UInt64;
begin
  if ACount < 1 then
    ACount := 1;
  case AKind of
    bkNext32: Result := DoNext32(ACount);
    bkNext64: Result := DoNext64(ACount);
  else
    Result := DoInit(ACount, ASeed);
  end;
end;

function TBenchSubject.Supports(AKind: TBenchKind): Boolean;
begin
  Result := AKind in FKinds;
end;

function TBenchSubject.DisplayName: string;
begin
  if FVariant = '' then
    Result := FName
  else
    Result := FName + ' (' + FVariant + ')';
end;

{ TPRNGSubject }

constructor TPRNGSubject.Create(AYear: Integer; const AName, AVariant,
  ASource: string; AGroup: TBenchGroup; ACanonical: Boolean;
  AFactory: TPRNGFactory; AParam: UInt64; ANext64: TNext64Loop;
  const ANote: string);
var
  LKinds: TBenchKinds;
begin
  LKinds := [bkNext32, bkInit];
  if Assigned(ANext64) then
    Include(LKinds, bkNext64);
  inherited Create(AYear, AName, AVariant, ASource, AGroup, LKinds, ACanonical, ANote);
  FFactory := AFactory;
  FParam := AParam;
  FNext64 := ANext64;
end;

destructor TPRNGSubject.Destroy;
begin
  Release;
  inherited;
end;

procedure TPRNGSubject.Prepare(ASeed: UInt64);
begin
  Release;
  FInstance := FFactory(ASeed, FParam);
end;

procedure TPRNGSubject.Release;
begin
  FreeAndNil(FInstance);
end;

function TPRNGSubject.DoNext32(ACount: Int64): UInt64;
var
  P: TCustomPRNG;
  Acc: UInt32;
begin
  P := FInstance;
  Acc := 0;
  // A while loop, not for: FPC rejects Int64 for-loop counters on 32-bit targets.
  while ACount > 0 do
  begin
    Acc := Acc xor P.Next;
    Dec(ACount);
  end;
  Result := Acc;
end;

function TPRNGSubject.DoNext64(ACount: Int64): UInt64;
begin
  if not Assigned(FNext64) then
    Result := inherited DoNext64(ACount)
  else
    Result := FNext64(FInstance, ACount);
end;

function TPRNGSubject.DoInit(ACount: Int64; ASeed: UInt64): UInt64;
var
  P: TCustomPRNG;
  Acc: UInt32;
begin
  Acc := 0;
  while ACount > 0 do
  begin
    P := FFactory(ASeed, FParam);
    try
      Acc := Acc xor P.Next;
    finally
      P.Free;
    end;
    Inc(ASeed);
    Dec(ACount);
  end;
  Result := Acc;
end;

{ TCSPRNGSubject }

constructor TCSPRNGSubject.Create(AYear: Integer; const AName, AVariant,
  ASource: string; ACanonical: Boolean; AFactory: TCSPRNGFactory;
  ANext64: TCSPRNGNext64Loop; const ANote: string);
var
  LKinds: TBenchKinds;
begin
  LKinds := [bkNext32, bkInit];
  if Assigned(ANext64) then
    Include(LKinds, bkNext64);
  inherited Create(AYear, AName, AVariant, ASource, bgCSPRNG, LKinds, ACanonical,
    ANote);
  FFactory := AFactory;
  FNext64 := ANext64;
end;

destructor TCSPRNGSubject.Destroy;
begin
  Release;
  inherited;
end;

procedure TCSPRNGSubject.Prepare(ASeed: UInt64);
begin
  Release;
  FInstance := FFactory(ASeed);
end;

procedure TCSPRNGSubject.Release;
begin
  FreeAndNil(FInstance);
end;

function TCSPRNGSubject.DoNext32(ACount: Int64): UInt64;
var
  P: TCustomCSPRNG;
  Acc: UInt32;
begin
  P := FInstance;
  Acc := 0;
  while ACount > 0 do
  begin
    Acc := Acc xor P.Next;
    Dec(ACount);
  end;
  Result := Acc;
end;

function TCSPRNGSubject.DoNext64(ACount: Int64): UInt64;
begin
  if not Assigned(FNext64) then
    Result := inherited DoNext64(ACount)
  else
    Result := FNext64(FInstance, ACount);
end;

function TCSPRNGSubject.DoInit(ACount: Int64; ASeed: UInt64): UInt64;
var
  P: TCustomCSPRNG;
  Acc: UInt32;
begin
  Acc := 0;
  while ACount > 0 do
  begin
    P := FFactory(ASeed);
    try
      Acc := Acc xor P.Next;
    finally
      P.Free;
    end;
    Inc(ASeed);
    Dec(ACount);
  end;
  Result := Acc;
end;

{ Baseline }

type
  // Does nothing but count. Its Next figure is the cost of the harness loop
  // plus one virtual call -- the floor under every other library number.
  TBaselineCounter = class(TCustomPRNG)
  private
    FState: UInt32;
  protected
    procedure SetSeed(ASeed: UInt64); override;
  public
    function Next: UInt32; override;
  end;

procedure TBaselineCounter.SetSeed(ASeed: UInt64);
begin
  FState := UInt32(ASeed);
end;

function TBaselineCounter.Next: UInt32;
begin
  Inc(FState);
  Result := FState;
end;

function NewBaseline(ASeed, AParam: UInt64): TCustomPRNG;
begin
  Result := TBaselineCounter.Create;
  TBaselineCounter(Result).SetSeed(ASeed);
end;

{ RTL }

type
  TRTLMode = (rmRandomInt, rmRandomFloat, rmRandom32Proc, rmRandomInt64);

  { TRTLSubject }
  // The compiler's built-in Random. It is one global generator, so Prepare
  // reseeds it through RandSeed rather than building an instance. What sits
  // behind it differs: Delphi uses a 32-bit LCG (through Random32Proc from
  // 10.3 on), FPC uses MT19937.
  TRTLSubject = class(TBenchSubject)
  private
    FMode: TRTLMode;
  protected
    function DoNext32(ACount: Int64): UInt64; override;
    function DoInit(ACount: Int64; ASeed: UInt64): UInt64; override;
  public
    constructor Create(AMode: TRTLMode; const AName, AVariant, ASource: string;
      ACanonical: Boolean; const ANote: string);
    procedure Prepare(ASeed: UInt64); override;
  end;

procedure SetRTLSeed(ASeed: UInt64);
begin
{$IFDEF FPC}
  RandSeed := Cardinal(ASeed);
{$ELSE}
  RandSeed := Integer(ASeed);
{$ENDIF}
end;

constructor TRTLSubject.Create(AMode: TRTLMode; const AName, AVariant,
  ASource: string; ACanonical: Boolean; const ANote: string);
var
  LKinds: TBenchKinds;
begin
  // Init seeds the one global generator, so measure it once, on Integer.
  if AMode = rmRandomInt then
    LKinds := [bkNext32, bkInit]
  else
    LKinds := [bkNext32];
  inherited Create(0, AName, AVariant, ASource, bgRTL, LKinds, ACanonical, ANote);
  FMode := AMode;
end;

procedure TRTLSubject.Prepare(ASeed: UInt64);
begin
  SetRTLSeed(ASeed);
end;

function TRTLSubject.DoNext32(ACount: Int64): UInt64;
var
  Acc: UInt32;
  Sum: Double;
begin
  Acc := 0;
  case FMode of
    rmRandomInt:
      while ACount > 0 do
      begin
        Acc := Acc xor UInt32(Random(MaxInt));
        Dec(ACount);
      end;
    rmRandomFloat:
      begin
        // Summing keeps the loop honest without adding a float-to-int
        // conversion per draw, which would cost as much as some generators.
        Sum := 0;
        while ACount > 0 do
        begin
          Sum := Sum + Random;
          Dec(ACount);
        end;
        Acc := UInt32(Trunc(Sum));
      end;
{$IFDEF FPC}
    rmRandomInt64:
      while ACount > 0 do
      begin
        Acc := Acc xor UInt32(Random(High(Int64)));
        Dec(ACount);
      end;
{$ELSE}
  {$IFNDEF OXYGENE}
  {$IF CompilerVersion >= 33}
    rmRandom32Proc:
      while ACount > 0 do
      begin
        Acc := Acc xor Random32Proc();
        Dec(ACount);
      end;
  {$IFEND}
  {$ENDIF}
{$ENDIF}
  end;
  Result := Acc;
end;

function TRTLSubject.DoInit(ACount: Int64; ASeed: UInt64): UInt64;
var
  Acc: UInt32;
begin
  // Seeding plus the first draw. FPC's MT19937 rebuilds its 624-word table on
  // the first Random after RandSeed changes, so this is not trivially cheap.
  Acc := 0;
  while ACount > 0 do
  begin
    SetRTLSeed(ASeed);
    Acc := Acc xor UInt32(Random(MaxInt));
    Inc(ASeed);
    Dec(ACount);
  end;
  Result := Acc;
end;

{ Holon.PRNG factories -- one per class; AParam is the class's own parameter. }

function NewMiddleSquare(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMiddleSquare.Create(ASeed, Integer(AParam)); end;

function NewLehmer(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TLehmer.Create(ASeed, AParam); end;

function NewLCG(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TLinearCongruential.Create(ASeed, AParam); end;

function NewLFG(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TLaggedFibonacci.Create(ASeed, AParam); end;

function NewLFSR(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TLFSR.Create(ASeed, AParam); end;

function NewBBS(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TBlumBlumShub.Create(ASeed, AParam); end;

function NewACORN(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TACORN.Create(ASeed, AParam); end;

function NewMIXMAX(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMIXMAX.Create(ASeed, AParam); end;

function NewAWC(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TAddWithCarry.Create(ASeed, AParam); end;

function NewSWB(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TSubtractWithBorrow.Create(ASeed, AParam); end;

function NewKISS(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TKISS.Create(ASeed, AParam); end;

function NewMWC(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMultiplyWithCarry.Create(ASeed, AParam); end;

function NewCMWC(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TComplementaryMWC.Create(ASeed, AParam); end;

function NewMT(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMersenneTwister.Create(ASeed, AParam); end;

function NewXorshift(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TXorshift.Create(ASeed, AParam); end;

function NewJSF(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TJSF.Create(ASeed, AParam); end;

function NewSplitMix(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TSplitMix64.Create(ASeed, AParam); end;

function NewPCG32(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TPCG32.Create(ASeed, AParam); end;

function NewRCB(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TRandomCycleBit.Create(ASeed, AParam); end;

function NewMulberry32(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMulberry32.Create(ASeed, AParam); end;

function NewMSWS(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TMiddleSquareWeyl.Create(ASeed, AParam); end;

function NewXorshiftRPlus(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TXorshiftRPlus.Create(ASeed, AParam); end;

function NewXoroshiro(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TXoroshiro128Plus.Create(ASeed, AParam); end;

function NewSquares(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TSquares.Create(ASeed, AParam); end;

function NewLXM(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TLXM.Create(ASeed, AParam); end;

function NewCWG(ASeed, AParam: UInt64): TCustomPRNG;
begin Result := TCollatzWeyl.Create(ASeed, AParam); end;

{ Holon.CSPRNG factories }

function NewISAAC(ASeed: UInt64): TCustomCSPRNG;
begin Result := TISAAC.Create(ASeed); end;

function NewISAAC64(ASeed: UInt64): TCustomCSPRNG;
begin Result := TISAAC64.Create(ASeed); end;

{ Next64 loops -- Next64 is not virtual, so each 64-bit class gets its own. }

function Loop64CWG(APRNG: TCustomPRNG; ACount: Int64): UInt64;
var
  G: TCollatzWeyl;
begin
  G := TCollatzWeyl(APRNG);
  Result := 0;
  while ACount > 0 do begin Result := Result xor G.Next64; Dec(ACount); end;
end;

function Loop64LXM(APRNG: TCustomPRNG; ACount: Int64): UInt64;
var
  G: TLXM;
begin
  G := TLXM(APRNG);
  Result := 0;
  while ACount > 0 do begin Result := Result xor G.Next64; Dec(ACount); end;
end;

function Loop64SplitMix(APRNG: TCustomPRNG; ACount: Int64): UInt64;
var
  G: TSplitMix64;
begin
  G := TSplitMix64(APRNG);
  Result := 0;
  while ACount > 0 do begin Result := Result xor G.Next64; Dec(ACount); end;
end;

function Loop64Xoroshiro(APRNG: TCustomPRNG; ACount: Int64): UInt64;
var
  G: TXoroshiro128Plus;
begin
  G := TXoroshiro128Plus(APRNG);
  Result := 0;
  while ACount > 0 do begin Result := Result xor G.Next64; Dec(ACount); end;
end;

function Loop64XorshiftRPlus(APRNG: TCustomPRNG; ACount: Int64): UInt64;
var
  G: TXorshiftRPlus;
begin
  G := TXorshiftRPlus(APRNG);
  Result := 0;
  while ACount > 0 do begin Result := Result xor G.Next64; Dec(ACount); end;
end;

function Loop64ISAAC64(ACSPRNG: TCustomCSPRNG; ACount: Int64): UInt64;
var
  G: TISAAC64;
begin
  G := TISAAC64(ACSPRNG);
  Result := 0;
  while ACount > 0 do begin Result := Result xor G.Next64; Dec(ACount); end;
end;

{$IFDEF BENCH_PCG_PASCAL}
{ pcg-pascal }

type
  TPCGVariant = (pvPCG32, pvPCG32OneSeq, pvPCG32Fast, pvPCG32si, pvPCG64si,
    pvSetSeq64XslRrRr);

  { TPCGPascalSubject }
  // pcg-pascal's low-level API: plain records and direct (non-virtual) calls,
  // so set against Holon.PRNG's own TPCG32 it shows what the class wrapper and
  // virtual dispatch cost on the same algorithm. Each loop is written out per
  // variant so no dispatch happens inside it.
  TPCGPascalSubject = class(TBenchSubject)
  private
    FVariant: TPCGVariant;
    FState32: TPCGState32;
    FState64: TPCGState64;
    FSetSeq64: TPCGStateSetSeq64;
    procedure Seed(ASeed: UInt64);
    function FirstDraw: UInt32;
  protected
    function DoNext32(ACount: Int64): UInt64; override;
    function DoNext64(ACount: Int64): UInt64; override;
    function DoInit(ACount: Int64; ASeed: UInt64): UInt64; override;
  public
    constructor Create(AVariant: TPCGVariant; const AName, ASource: string;
      AKinds: TBenchKinds; ACanonical: Boolean; const ANote: string = '');
    procedure Prepare(ASeed: UInt64); override;
  end;

const
  // The stream selector pcg32-demo uses; any value works.
  PCGStream = UInt64(54);

constructor TPCGPascalSubject.Create(AVariant: TPCGVariant; const AName,
  ASource: string; AKinds: TBenchKinds; ACanonical: Boolean; const ANote: string);
begin
  inherited Create(2014, 'PCG', AName, ASource, bgPCGPascal, AKinds, ACanonical, ANote);
  FVariant := AVariant;
end;

procedure TPCGPascalSubject.Seed(ASeed: UInt64);
begin
  case FVariant of
    pvPCG32, pvSetSeq64XslRrRr:
      PCG_SetSeq64_SRandom(FSetSeq64, ASeed, PCGStream);
    pvPCG32OneSeq, pvPCG64si:
      PCG_OneSeq64_SRandom(FState64, ASeed);
    pvPCG32Fast:
      PCG_MCG64_SRandom(FState64, ASeed);
    pvPCG32si:
      PCG_OneSeq32_SRandom(FState32, UInt32(ASeed));
  end;
end;

function TPCGPascalSubject.FirstDraw: UInt32;
begin
  case FVariant of
    pvPCG32:           Result := PCG_SetSeq64_XSH_RR_32_Random(FSetSeq64);
    pvPCG32OneSeq:     Result := PCG_OneSeq64_XSH_RR_32_Random(FState64);
    pvPCG32Fast:       Result := PCG_MCG64_XSH_RS_32_Random(FState64);
    pvPCG32si:         Result := PCG_OneSeq32_RXS_M_XS_32_Random(FState32);
    pvPCG64si:         Result := UInt32(PCG_OneSeq64_RXS_M_XS_64_Random(FState64) shr 32);
  else
    Result := UInt32(PCG_SetSeq64_XSL_RR_RR_64_Random(FSetSeq64) shr 32);
  end;
end;

procedure TPCGPascalSubject.Prepare(ASeed: UInt64);
begin
  Seed(ASeed);
end;

function TPCGPascalSubject.DoNext32(ACount: Int64): UInt64;
var
  Acc: UInt32;
begin
  Acc := 0;
  case FVariant of
    pvPCG32:
      while ACount > 0 do
      begin
        Acc := Acc xor PCG_SetSeq64_XSH_RR_32_Random(FSetSeq64);
        Dec(ACount);
      end;
    pvPCG32OneSeq:
      while ACount > 0 do
      begin
        Acc := Acc xor PCG_OneSeq64_XSH_RR_32_Random(FState64);
        Dec(ACount);
      end;
    pvPCG32Fast:
      while ACount > 0 do
      begin
        Acc := Acc xor PCG_MCG64_XSH_RS_32_Random(FState64);
        Dec(ACount);
      end;
    pvPCG32si:
      while ACount > 0 do
      begin
        Acc := Acc xor PCG_OneSeq32_RXS_M_XS_32_Random(FState32);
        Dec(ACount);
      end;
    pvPCG64si:
      while ACount > 0 do
      begin
        Acc := Acc xor UInt32(PCG_OneSeq64_RXS_M_XS_64_Random(FState64) shr 32);
        Dec(ACount);
      end;
    pvSetSeq64XslRrRr:
      while ACount > 0 do
      begin
        Acc := Acc xor UInt32(PCG_SetSeq64_XSL_RR_RR_64_Random(FSetSeq64) shr 32);
        Dec(ACount);
      end;
  end;
  Result := Acc;
end;

function TPCGPascalSubject.DoNext64(ACount: Int64): UInt64;
begin
  Result := 0;
  case FVariant of
    pvPCG64si:
      while ACount > 0 do
      begin
        Result := Result xor PCG_OneSeq64_RXS_M_XS_64_Random(FState64);
        Dec(ACount);
      end;
    pvSetSeq64XslRrRr:
      while ACount > 0 do
      begin
        Result := Result xor PCG_SetSeq64_XSL_RR_RR_64_Random(FSetSeq64);
        Dec(ACount);
      end;
  else
    Result := inherited DoNext64(ACount);
  end;
end;

function TPCGPascalSubject.DoInit(ACount: Int64; ASeed: UInt64): UInt64;
var
  Acc: UInt32;
begin
  // A record needs no construction, so this is seeding plus one draw.
  Acc := 0;
  while ACount > 0 do
  begin
    Seed(ASeed);
    Acc := Acc xor FirstDraw;
    Inc(ASeed);
    Dec(ACount);
  end;
  Result := Acc;
end;
{$ENDIF}

{ TBenchCatalog }

constructor TBenchCatalog.Create;
begin
  inherited Create;
  RegisterAllSubjects(Self);
end;

destructor TBenchCatalog.Destroy;
var
  i: Integer;
begin
  for i := 0 to High(FItems) do
    FItems[i].Free;
  FItems := nil;
  inherited;
end;

procedure TBenchCatalog.Add(ASubject: TBenchSubject);
begin
  SetLength(FItems, Length(FItems) + 1);
  FItems[High(FItems)] := ASubject;
end;

function TBenchCatalog.GetCount: Integer;
begin
  Result := Length(FItems);
end;

function TBenchCatalog.GetItem(AIndex: Integer): TBenchSubject;
begin
  Result := FItems[AIndex];
end;

procedure TBenchCatalog.SelectCanonical;
var
  i: Integer;
begin
  for i := 0 to High(FItems) do
    FItems[i].Enabled := FItems[i].Canonical;
end;

procedure TBenchCatalog.SelectAll;
var
  i: Integer;
begin
  for i := 0 to High(FItems) do
    FItems[i].Enabled := True;
end;

procedure TBenchCatalog.SelectNone;
var
  i: Integer;
begin
  for i := 0 to High(FItems) do
    FItems[i].Enabled := False;
end;

function TBenchCatalog.SelectMatching(const AText: string; AEnable: Boolean): Integer;
var
  i: Integer;
  Needle, Hay: string;
begin
  Result := 0;
  Needle := LowerCase(Trim(AText));
  if Needle = '' then
    Exit;
  for i := 0 to High(FItems) do
  begin
    Hay := LowerCase(FItems[i].DisplayName + ' ' + FItems[i].Source + ' ' +
      BenchGroupNames[FItems[i].Group]);
    if Pos(Needle, Hay) > 0 then
    begin
      FItems[i].Enabled := AEnable;
      Inc(Result);
    end;
  end;
end;

function TBenchCatalog.EnabledCount: Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to High(FItems) do
    if FItems[i].Enabled then
      Inc(Result);
end;

{ Registration }

procedure RegisterAllSubjects(ACatalog: TBenchCatalog);

  procedure Lib(AYear: Integer; const AName, AVariant, ASource: string;
    ACanonical: Boolean; AFactory: TPRNGFactory; AParam: UInt64;
    ANext64: TNext64Loop = nil; const ANote: string = '');
  begin
    ACatalog.Add(TPRNGSubject.Create(AYear, AName, AVariant, ASource, bgLibrary,
      ACanonical, AFactory, AParam, ANext64, ANote));
  end;

var
  i: Integer;
begin
  // Baseline and the compiler's own Random come first: they are the yardsticks.
  ACatalog.Add(TPRNGSubject.Create(0, 'Baseline', 'counter', 'TBaselineCounter',
    bgBaseline, True, NewBaseline, 0, nil,
    'harness loop + one virtual call; the floor under every TCustomPRNG figure'));

{$IFDEF FPC}
  ACatalog.Add(TRTLSubject.Create(rmRandomInt, 'RTL Random', 'Integer',
    'System.Random(MaxInt)', True, 'FPC: MT19937 behind it; 31-bit range'));
  ACatalog.Add(TRTLSubject.Create(rmRandomFloat, 'RTL Random', 'Float',
    'System.Random', True, 'Extended/Double in [0, 1)'));
  ACatalog.Add(TRTLSubject.Create(rmRandomInt64, 'RTL Random', 'Int64',
    'System.Random(High(Int64))', False, 'FPC: two MT19937 draws per call'));
{$ELSE}
{$IFDEF OXYGENE}
  ACatalog.Add(TRTLSubject.Create(rmRandomInt, 'RTL Random', 'Integer',
    'Random(MaxInt)', True, 'Oxygene: the Elements RTL Random class; 31-bit range'));
{$ELSE}
  ACatalog.Add(TRTLSubject.Create(rmRandomInt, 'RTL Random', 'Integer',
    'System.Random(MaxInt)', True, 'Delphi: 32-bit LCG behind it; 31-bit range'));
{$ENDIF}
  ACatalog.Add(TRTLSubject.Create(rmRandomFloat, 'RTL Random', 'Float',
    'System.Random', True, 'Extended/Double in [0, 1)'));
  {$IFNDEF OXYGENE}
  {$IF CompilerVersion >= 33}
  ACatalog.Add(TRTLSubject.Create(rmRandom32Proc, 'RTL Random', 'Random32Proc',
    'System.Random32Proc', False, 'the raw 32-bit hook (Delphi 10.3+)'));
  {$IFEND}
  {$ENDIF}
{$ENDIF}

  // The library, in the order of README.md's master table.
  Lib(1946, 'Middle-square', '8 digits', 'TMiddleSquare', True, NewMiddleSquare, 8,
    nil, 'output < 10^8, not full 32-bit');
  Lib(1946, 'Middle-square', '4 digits', 'TMiddleSquare', False, NewMiddleSquare, 4,
    nil, 'output < 10^4');
  Lib(1951, 'Lehmer', 'MINSTD 16807', 'TLehmer', True, NewLehmer, 0, nil,
    '31-bit output');
  Lib(1951, 'Lehmer', 'MINSTD 48271', 'TLehmer', False, NewLehmer, 1, nil,
    '31-bit output');

  for i := 0 to LCGPresetCount - 1 do
    Lib(1958, 'LCG', LCGPresets[i].Name, 'TLinearCongruential', i = LCG_RANQD1,
      NewLCG, i);

  Lib(1958, 'Lagged Fibonacci', '55,24', 'TLaggedFibonacci', True, NewLFG, 0);
  Lib(1958, 'Lagged Fibonacci', '17,5', 'TLaggedFibonacci', False, NewLFG, 1);
  Lib(1965, 'LFSR', '', 'TLFSR', True, NewLFSR, DefaultLFSRPolynomial, nil,
    'bit generator: 32 steps per Next');
  Lib(1986, 'Blum Blum Shub', '64-bit M', 'TBlumBlumShub', True, NewBBS,
    UInt64(3000000019) * UInt64(3000000007), nil,
    'bit generator; wide M takes the shift-add MulMod path');
  Lib(1986, 'Blum Blum Shub', '32-bit M', 'TBlumBlumShub', False, NewBBS,
    UInt64(65519) * UInt64(65479), nil,
    'bit generator; M < 2^32 takes the single-multiply path');
  Lib(1989, 'ACORN', 'order 10', 'TACORN', True, NewACORN, 10);
  Lib(1989, 'ACORN', 'order 32', 'TACORN', False, NewACORN, 32);
  Lib(1991, 'MIXMAX', 'N=17', 'TMIXMAX', True, NewMIXMAX, 0);
  Lib(1991, 'Add-with-carry', '', 'TAddWithCarry', True, NewAWC, 0);
  Lib(1991, 'Subtract-with-borrow', '', 'TSubtractWithBorrow', True, NewSWB, 0);
  Lib(1993, 'KISS', '', 'TKISS', True, NewKISS, 0);
  Lib(1994, 'Multiply-with-carry', '', 'TMultiplyWithCarry', True, NewMWC, 4294957665);
  Lib(1997, 'CMWC', '4096', 'TComplementaryMWC', True, NewCMWC, 0);
  Lib(1998, 'Mersenne Twister', 'MT19937', 'TMersenneTwister', True, NewMT, 0);
  Lib(2003, 'Xorshift', 'xorshift32', 'TXorshift', True, NewXorshift, 0);
  Lib(2003, 'Xorshift', 'xorshift64', 'TXorshift', False, NewXorshift, 1);
  Lib(2003, 'Xorshift', 'xorshift128', 'TXorshift', False, NewXorshift, 2);
  Lib(2007, 'JSF', '', 'TJSF', True, NewJSF, 0);
  Lib(2014, 'SplitMix', '', 'TSplitMix64', True, NewSplitMix, DefaultSplitMixGamma,
    Loop64SplitMix);
  Lib(2014, 'PCG32', '', 'TPCG32', True, NewPCG32, 0);
  Lib(2016, 'RCB', '', 'TRandomCycleBit', True, NewRCB, 0);
  Lib(2017, 'Mulberry32', '', 'TMulberry32', True, NewMulberry32, 0);
  Lib(2017, 'Middle-Square Weyl', '', 'TMiddleSquareWeyl', True, NewMSWS,
    DefaultMswsKey);
  Lib(2018, 'xorshiftr+', '', 'TXorshiftRPlus', True, NewXorshiftRPlus, 0,
    Loop64XorshiftRPlus);
  Lib(2018, 'Xoroshiro128+', '', 'TXoroshiro128Plus', True, NewXoroshiro, 0,
    Loop64Xoroshiro);
  Lib(2020, 'Squares', '', 'TSquares', True, NewSquares, DefaultSquaresKey);
  Lib(2021, 'LXM', 'L64X128Mix', 'TLXM', True, NewLXM, 0, Loop64LXM);
  Lib(2023, 'Collatz-Weyl', 'CWG64', 'TCollatzWeyl', True, NewCWG, 0, Loop64CWG);

  // The cryptographic generators, a separate class hierarchy.
  ACatalog.Add(TCSPRNGSubject.Create(1996, 'ISAAC', '', 'TISAAC', True, NewISAAC,
    nil, 'cryptographic; refills 256 words at a time'));
  ACatalog.Add(TCSPRNGSubject.Create(1996, 'ISAAC-64', '', 'TISAAC64', True,
    NewISAAC64, Loop64ISAAC64, 'cryptographic; refills 256 words at a time'));

{$IFDEF BENCH_PCG_PASCAL}
  ACatalog.Add(TPCGPascalSubject.Create(pvPCG32, 'pcg32',
    'PCG_SetSeq64_XSH_RR_32', [bkNext32, bkInit], True,
    'same algorithm as TPCG32, as a record with direct calls'));
  ACatalog.Add(TPCGPascalSubject.Create(pvPCG32OneSeq, 'pcg32_oneseq',
    'PCG_OneSeq64_XSH_RR_32', [bkNext32, bkInit], False));
  ACatalog.Add(TPCGPascalSubject.Create(pvPCG32Fast, 'pcg32_fast',
    'PCG_MCG64_XSH_RS_32', [bkNext32, bkInit], True,
    'MCG: no increment, shorter period'));
  ACatalog.Add(TPCGPascalSubject.Create(pvPCG32si, 'pcg32si',
    'PCG_OneSeq32_RXS_M_XS_32', [bkNext32, bkInit], False,
    'insecure: output is a permutation of 32-bit state'));
  ACatalog.Add(TPCGPascalSubject.Create(pvPCG64si, 'pcg64si',
    'PCG_OneSeq64_RXS_M_XS_64', [bkNext32, bkNext64, bkInit], False,
    'insecure: output is a permutation of 64-bit state'));
  ACatalog.Add(TPCGPascalSubject.Create(pvSetSeq64XslRrRr, 'setseq64 xsl_rr_rr_64',
    'PCG_SetSeq64_XSL_RR_RR_64', [bkNext32, bkNext64, bkInit], False));
{$ENDIF}
end;

end.
