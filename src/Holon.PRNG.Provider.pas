unit Holon.PRNG.Provider;

{$I Holon.PRNG.inc}

interface

uses
  SysUtils, Holon.PRNG, Holon.PRNG.Interfaces;

type
  // Builds a generator from a fixture-style (seed, param) pair, matching every
  // generator's uniform Create(ASeed, AParam) constructor shape.
  TPRNGFactory = function(ASeed, AParam: UInt64): IPRNG;

// Builds the generator registered under AName -- the same lowercase name its
// tests/data/<name>.csv fixture and RunFixture call use. Raises if AName is not
// registered. The result is IPRNG-only: never cast it back to a class type and
// never call .Free on it -- lifetime is entirely refcount-managed, unlike a
// generator built directly via TXxx.Create.
function CreatePRNG(const AName: string; ASeed, AParam: UInt64): IPRNG;

// Every name CreatePRNG recognizes, in registration order.
function PRNGNames: TArray<string>;

implementation

uses
  Holon.PRNG.MiddleSquare, Holon.PRNG.Lehmer, Holon.PRNG.LCG, Holon.PRNG.LFG,
  Holon.PRNG.LFSR, Holon.PRNG.BBS, Holon.PRNG.ACORN, Holon.PRNG.MIXMAX,
  Holon.PRNG.AWC, Holon.PRNG.SWB, Holon.PRNG.KISS, Holon.PRNG.MWC,
  Holon.PRNG.CMWC, Holon.PRNG.MT19937, Holon.PRNG.Xorshift, Holon.PRNG.JSF,
  Holon.PRNG.SplitMix, Holon.PRNG.PCG, Holon.PRNG.RCB, Holon.PRNG.Mulberry32,
  Holon.PRNG.MSWS, Holon.PRNG.XorshiftRPlus, Holon.PRNG.Xoroshiro128Plus,
  Holon.PRNG.Squares, Holon.PRNG.LXM, Holon.PRNG.CWG;

type
  TPRNGRegistration = record
    Name: string;
    Factory: TPRNGFactory;
  end;

function CreateMiddleSquare(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TMiddleSquare.Create(ASeed, Integer(AParam));
end;

function CreateLehmer(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TLehmer.Create(ASeed, AParam);
end;

function CreateLCG(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TLinearCongruential.Create(ASeed, AParam);
end;

function CreateLFG(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TLaggedFibonacci.Create(ASeed, AParam);
end;

function CreateLFSR(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TLFSR.Create(ASeed, AParam);
end;

function CreateBBS(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TBlumBlumShub.Create(ASeed, AParam);
end;

function CreateACORN(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TACORN.Create(ASeed, AParam);
end;

function CreateMIXMAX(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TMIXMAX.Create(ASeed, AParam);
end;

function CreateAWC(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TAddWithCarry.Create(ASeed, AParam);
end;

function CreateSWB(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TSubtractWithBorrow.Create(ASeed, AParam);
end;

function CreateKISS(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TKISS.Create(ASeed, AParam);
end;

function CreateMWC(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TMultiplyWithCarry.Create(ASeed, AParam);
end;

function CreateCMWC(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TComplementaryMWC.Create(ASeed, AParam);
end;

function CreateMT19937(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TMersenneTwister.Create(ASeed, AParam);
end;

function CreateXorshift(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TXorshift.Create(ASeed, AParam);
end;

function CreateJSF(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TJSF.Create(ASeed, AParam);
end;

function CreateSplitMix(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TSplitMix64.Create(ASeed, AParam);
end;

function CreatePCG32(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TPCG32.Create(ASeed, AParam);
end;

function CreateRCB(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TRandomCycleBit.Create(ASeed, AParam);
end;

function CreateMulberry32(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TMulberry32.Create(ASeed, AParam);
end;

function CreateMSWS(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TMiddleSquareWeyl.Create(ASeed, AParam);
end;

function CreateXorshiftRPlus(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TXorshiftRPlus.Create(ASeed, AParam);
end;

function CreateXoroshiro128Plus(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TXoroshiro128Plus.Create(ASeed, AParam);
end;

function CreateSquares(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TSquares.Create(ASeed, AParam);
end;

function CreateLXM(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TLXM.Create(ASeed, AParam);
end;

function CreateCWG(ASeed, AParam: UInt64): IPRNG;
begin
  Result := TCollatzWeyl.Create(ASeed, AParam);
end;

const
  Registrations: array[0..25] of TPRNGRegistration = (
    (Name: 'middle_square';      Factory: CreateMiddleSquare),
    (Name: 'lehmer';             Factory: CreateLehmer),
    (Name: 'lcg';                Factory: CreateLCG),
    (Name: 'lfg';                Factory: CreateLFG),
    (Name: 'lfsr';               Factory: CreateLFSR),
    (Name: 'bbs';                Factory: CreateBBS),
    (Name: 'acorn';              Factory: CreateACORN),
    (Name: 'mixmax';             Factory: CreateMIXMAX),
    (Name: 'awc';                Factory: CreateAWC),
    (Name: 'swb';                Factory: CreateSWB),
    (Name: 'kiss';               Factory: CreateKISS),
    (Name: 'mwc';                Factory: CreateMWC),
    (Name: 'cmwc';               Factory: CreateCMWC),
    (Name: 'mt19937';            Factory: CreateMT19937),
    (Name: 'xorshift';           Factory: CreateXorshift),
    (Name: 'jsf';                Factory: CreateJSF),
    (Name: 'splitmix';           Factory: CreateSplitMix),
    (Name: 'pcg32';              Factory: CreatePCG32),
    (Name: 'rcb';                Factory: CreateRCB),
    (Name: 'mulberry32';         Factory: CreateMulberry32),
    (Name: 'msws';               Factory: CreateMSWS),
    (Name: 'xorshiftr_plus';     Factory: CreateXorshiftRPlus),
    (Name: 'xoroshiro128plus';   Factory: CreateXoroshiro128Plus),
    (Name: 'squares';            Factory: CreateSquares),
    (Name: 'lxm';                Factory: CreateLXM),
    (Name: 'cwg';                Factory: CreateCWG)
  );

function CreatePRNG(const AName: string; ASeed, AParam: UInt64): IPRNG;
var
  i: Integer;
begin
  for i := Low(Registrations) to High(Registrations) do
    if SameText(Registrations[i].Name, AName) then
    begin
      Result := Registrations[i].Factory(ASeed, AParam);
      Exit;
    end;
  raise Exception.CreateFmt('No PRNG registered under name "%s"', [AName]);
end;

function PRNGNames: TArray<string>;
var
  i: Integer;
begin
  SetLength(Result, Length(Registrations));
  for i := Low(Registrations) to High(Registrations) do
    Result[i] := Registrations[i].Name;
end;

end.
