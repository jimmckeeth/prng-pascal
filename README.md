# PRNG Algorithms in Object Pascal

A collection of **P**seudo**R**andom **N**umber **G**enerators (PRNG), a few **C**ryptographically **S**ecure PRNGs, and a couple [low discrepancy sequences](LOWDISCSEQ.md) (van der Corput and Halton) in Object Pascal for Delphi and Free Pascal.

Check out the [benchmark results](samples/benchmark/README.md) for a speed comparison. 

* [**GENERATORS**.md](GENERATORS.md) describes each algorithm and exactly how it was validated.
* [**LOWDISCSEQ**.md](LOWDISCSEQ.md) describes the low discrepancy sequences - deterministic, index-driven, generators designed for even coverage rather than statistical randomness (similar but technically the opposite of a PRNG) found under `Holon.LowDiscSeq.*`.

## Related Projects

- [**PCG Pascal**](https://github.com/jimmckeeth/pcg-pascal) - A full implementation of [PCG family](https://pcg-random.org/) Random Number Generators for in Object Pascal for Delphi and Free Pascal. If you want something beyond the `PCG32` implementation included locally, the full family is also available.
- [**DelphiCSPRNG**](https://github.com/jimmckeeth/DelphiCSPRNG) - CSPRNG🔒 library for Delphi relying on native operating systems True random providers.
- [**ChaChaPascal**](https://github.com/jimmckeeth/ChaChaPascal) - ChaCha/Salsa20 [CSPRNG🔒, Hash, cipher] implementation in Object Pascal, FPC, and Delphi.

## Using a generator

Every generator derives from `TCustomPRNG` in `Holon.PRNG`, takes its seed and
parameters through the constructor, and returns 32 bits from `Next`. Lifetime is
manual: whoever creates a generator frees it, or hands it to `SetDefaultPRNG`.

```pascal
uses
  Holon.PRNG, Holon.PRNG.Xoroshiro128Plus;

var
  PRNG: TXoroshiro128Plus;
  i: Integer;
begin
  PRNG := TXoroshiro128Plus.Create(12345);
  try
    for i := 1 to 10 do
      Writeln(PRNG.Next);
  finally
    PRNG.Free;
  end;
end;
```

`Holon.PRNG` also provides `Randomize` and `RandomNumber`, mirroring the RTL's
`Randomize` / `Random`. They run on whichever generator the application installs,
and no unit installs itself:

```pascal
SetDefaultPRNG(TMersenneTwister.Create(12345));  // IPRNG, refcounted from here on
Randomize;                                       // reseeds from the clock
Writeln(RandomNumber);
```

Every generator also implements `IPRNG` (`Holon.PRNG.Interfaces`), which is what
`Holon.PRNG.Provider` builds by name instead of by unit/class:

```pascal
uses
  Holon.PRNG.Provider;

var
  PRNG: IPRNG;  // refcounted -- no .Free
  i: Integer;
begin
  PRNG := CreatePRNG('xoroshiro128plus', 12345, 0);
  for i := 1 to 10 do
    Writeln(PRNG.Next);
end;
```

`PRNG.Fill(Buffer)` fills a `var Buffer: array of UInt32` with successive draws, exactly
as repeated `Next` calls would. Prefer it when you want many values through an
`IPRNG`: one interface call per buffer instead of one per value, which matters where
interface calls are dear (see the Oxygene benchmark below).

The two lifetimes must not mix on one instance: a generator built by hand and freed
manually should never also be held through an interface-typed variable, and a
generator built by `CreatePRNG` should never be cast back to a class type or freed.
See `CLAUDE.md`'s Architecture section for why that boundary matters.

Generators whose natural output is a single bit — Blum Blum Shub and the LFSR —
derive from `TBitPRNG` and add `NextBit`; their `Next` packs 32 of those. The
64-bit generators add `Next64`, with `Next` returning its high 32 bits.

Two generators span less than the full 32-bit range by construction: the
middle-square method produces values below `10^digits`, and Lehmer below
`2^31 - 1`.

| Generator | Unit | Class |
| --------- | ---- | ----- |
| Middle-square | `Holon.PRNG.MiddleSquare` | `TMiddleSquare` |
| Lehmer | `Holon.PRNG.Lehmer` | `TLehmer` |
| Linear congruential | `Holon.PRNG.LCG` | `TLinearCongruential` |
| Lagged Fibonacci | `Holon.PRNG.LFG` | `TLaggedFibonacci` |
| Linear-feedback shift register | `Holon.PRNG.LFSR` | `TLFSR` |
| Blum Blum Shub | `Holon.PRNG.BBS` | `TBlumBlumShub` |
| ACORN | `Holon.PRNG.ACORN` | `TACORN` |
| MIXMAX | `Holon.PRNG.MIXMAX` | `TMIXMAX` |
| Add-with-carry | `Holon.PRNG.AWC` | `TAddWithCarry` |
| Subtract-with-borrow | `Holon.PRNG.SWB` | `TSubtractWithBorrow` |
| KISS | `Holon.PRNG.KISS` | `TKISS` |
| Multiply-with-carry | `Holon.PRNG.MWC` | `TMultiplyWithCarry` |
| Complementary multiply-with-carry | `Holon.PRNG.CMWC` | `TComplementaryMWC` |
| Mersenne Twister | `Holon.PRNG.MT19937` | `TMersenneTwister` |
| Xorshift | `Holon.PRNG.Xorshift` | `TXorshift` |
| JSF | `Holon.PRNG.JSF` | `TJSF` |
| SplitMix | `Holon.PRNG.SplitMix` | `TSplitMix64` |
| PCG32 | `Holon.PRNG.PCG` | `TPCG32` |
| Random Cycle Bit | `Holon.PRNG.RCB` | `TRandomCycleBit` |
| Mulberry32 | `Holon.PRNG.Mulberry32` | `TMulberry32` |
| Middle-Square Weyl | `Holon.PRNG.MSWS` | `TMiddleSquareWeyl` |
| xorshiftr+ | `Holon.PRNG.XorshiftRPlus` | `TXorshiftRPlus` |
| Xoroshiro128+ | `Holon.PRNG.Xoroshiro128Plus` | `TXoroshiro128Plus` |
| Squares | `Holon.PRNG.Squares` | `TSquares` |
| LXM | `Holon.PRNG.LXM` | `TLXM` |
| Collatz-Weyl | `Holon.PRNG.CWG` | `TCollatzWeyl` |
| ISAAC 🔒 | `Holon.CSPRNG.ISAAC` | `TISAAC` |
| ISAAC-64 🔒 | `Holon.CSPRNG.ISAAC` | `TISAAC64` |

The cryptographic generators in `Holon.CSPRNG.*` (ISAAC and ISAAC-64 so far) derive
from `TCustomCSPRNG` in `Holon.CSPRNG.Core` instead. It is a sibling of
`TCustomPRNG`, not a descendant, because their seeds are blocks of words rather
than a single `UInt64`: ISAAC is built from a `TISAACSeed` / `TISAAC64Seed` array,
or from a `UInt64` through a convenience overload. Lifetime is manual, as above.

## Not yet implemented

Measured against Wikipedia's [List of random number
generators](https://en.wikipedia.org/wiki/List_of_random_number_generators), the
table above covers every entry from 1946 to 2023 except the following. Park–Miller
(1988) is not listed here because it is already covered: it is `TLehmer`, whose two
variants are C++'s `minstd_rand0` and `minstd_rand`.

| Generator | Date | Notes |
| --------- | ---- | ----- |
| Wichmann–Hill | 1982 | Three combined LCGs. Excel's `RAND`, and Python's default through 2.2. |
| Rule 30 | 1983 | Cellular automaton; the odd one out structurally. |
| Inversive congruential (ICG) | 1986 | Uses modular inverses, so it has no lattice structure. |
| Maximally periodic reciprocals | 1992 | Number-theoretic. Never used in practice. |
| xorwow | 2003 | Marsaglia's xorshift plus a Weyl sequence; the CUDA cuRAND default. |
| WELL | 2006 | An LFSR relative of MT, fixing MT's recovery from poor state. |
| SFC | 2010 | Small Fast Chaotic; a close cousin of JSF, already present. |
| ARS / Threefry / Philox | 2011 | Counter-based, derived from AES and Threefish. Philox is a natural companion to Squares. |
| WELLDOC | 2013 | Based on infinite words. |
| MELG-64 | 2018 | 64-bit maximally equidistributed, Mersenne-prime period. |

## Building and testing

Free Pascal, from the repository root:

```sh
mkdir -p out
fpc -Fu./src -Fu./tests -FE./out -FU./out ./tests/test_mt19937.dpr && ./out/test_mt19937
fpc -Fu./src -FE./out -FU./out ./samples/algos/sample_all.dpr && ./out/sample_all
```

Each generator has a test that checks it against recorded values in
`tests/data/<name>.csv`. Where the algorithm has published test vectors — MINSTD,
MSVC's `rand()`, the ANSI C LCG, and MT19937 seeded with 5489 — those sequences
are the fixture rows, so the suite is anchored to the literature rather than only
to itself.

Beyond the fixtures, `test_prng_streams` compares long output streams with digests
taken before the generators were optimized, `test_prng_optimizations` replays the
original arithmetic next to the optimized code, `test_prng_provider` checks the
name-keyed registry, and `test_prng_bench` (add `-Fu./samples/benchmark/cli`) covers the benchmark
units. `test_prng_trace` needs `-dPRNG_TRACE` and a unit folder of its own; see
[`samples/visualization/`](samples/visualization/README.md).

### Benchmark

[`samples/benchmark/cli/`](samples/benchmark/cli/README.md) holds `prng_bench`, which times every generator here,
ISAAC included, against the compiler's built-in `Random` (and, with
`BENCH_PCG_PASCAL` defined, [pcg-pascal](https://github.com/jimmckeeth/pcg-pascal)):

#### Delphi

```dos
rsvars.bat
msbuild .\samples\benchmark\cli\prng_bench.dproj /t:Build /p:Config=Release /p:Platform=Win64
.\out\Win64\Release\prng_bench.exe
```

#### FPC

```sh
mkdir -p out/units
fpc -O3 -Fu./src -FE./out -FU./out/units ./samples/benchmark/cli/prng_bench.dpr
./out/prng_bench
```

### Oxygene (Elements)

The same sources also build, unchanged, with RemObjects Oxygene on the Elements
Island back end (native code through LLVM) for Linux64, Win32 and Win64:
[`src/oxygene/`](src/oxygene/README.md) holds the project files and a thin shim for
the Delphi runtime routines the sources use, and
[`oxygene.md`](src/oxygene/oxygene.md) lists the compiler and back-end issues found.
All 26 generators match their fixtures and pinned stream digests on Linux, and the
first 100,000 draws on every platform. Called through a class reference, Oxygene is
level with FPC and Delphi on 64-bit and faster than Delphi on Win32. Its interface
calls cost about 4 ns more, which roughly doubles the cheapest generators when used
through `IPRNG`; `IPRNG.Fill` recovers all of it. The measurements are in that
README.

Everything is built and tested in FPC 3.2.3 under Linux, and Delphi 13.2 under Win32, Win64, & Linux64.

