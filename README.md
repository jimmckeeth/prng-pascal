# PRNG Object Pascal

A collection of **P**seudoRandom **N**umber Generators (PRNG) in Object Pascal for Delphi and Free Pascal.

[**GENERATORS.md**](GENERATORS.md) describes each algorithm and exactly how it was validated.

This repository also has a separate family of **low-discrepancy sequences**
(deterministic, index-driven, designed for even coverage rather than
statistical randomness — the opposite goal of a PRNG) under `Holon.LowDiscSeq.*`.
See [**LOWDISCSEQ.md**](LOWDISCSEQ.md) for van der Corput and Halton; they
aren't in the table below since they aren't pseudorandom generators.

| ✅    | Generator                                                    | Date | First proponents                                             |
| ---- | ------------------------------------------------------------ | ---- | ------------------------------------------------------------ |
| ✅    | [Middle-square method](https://en.wikipedia.org/wiki/Middle-square_method) | 1946 | [J. von Neumann](https://en.wikipedia.org/wiki/John_von_Neumann) |
| ✅    | [Lehmer generator](https://en.wikipedia.org/wiki/Lehmer_random_number_generator) | 1951 | [D. H. Lehmer](https://en.wikipedia.org/wiki/D._H._Lehmer)   |
| ✅    | [Linear congruential generator](https://en.wikipedia.org/wiki/Linear_congruential_generator) (LCG) | 1958 | W. E. Thomson; A. Rotenberg                                  |
| ✅    | [Lagged Fibonacci generator](https://en.wikipedia.org/wiki/Lagged_Fibonacci_generator) (LFG) | 1958 | G. J. Mitchell and D. P. Moore                               |
| ✅    | [Linear-feedback shift register](https://en.wikipedia.org/wiki/Linear-feedback_shift_register) (LFSR) | 1965 | R. C. Tausworthe                                             |
| ✅    | [Blum Blum Shub](https://en.wikipedia.org/wiki/Blum_Blum_Shub) | 1986 | M. Blum, L. Blum and M. Shub                                 |
| ✅    | [ACORN generator](https://en.wikipedia.org/wiki/ACORN_PRNG)  | 1989 | R. S. Wikramaratna                                           |
| ✅    | [MIXMAX generator](https://en.wikipedia.org/wiki/MIXMAX_generator) | 1991 | G. K. Savvidy and N. G. Ter-Arutyunyan-Savvidy               |
| ✅    | Add-with-carry (AWC)                                         | 1991 | G. Marsaglia and A. Zaman                                    |
| ✅    | Subtract-with-borrow (SWB)                                   | 1991 | G. Marsaglia and A. Zaman                                    |
| ✅    | [KISS](https://en.wikipedia.org/wiki/KISS_(algorithm))       | 1993 | G. Marsaglia                                                 |
| ✅    | [Multiply-with-carry](https://en.wikipedia.org/wiki/Multiply-with-carry) (MWC) | 1994 | G. Marsaglia; C. Koç                                         |
| ✅    | [Mersenne Twister](https://en.wikipedia.org/wiki/Mersenne_Twister) (MT) | 1998 | M. Matsumoto and T. Nishimura                                |
| ✅    | [Complementary-multiply-with-carry](https://en.wikipedia.org/wiki/Complementary-multiply-with-carry) (CMWC) | 1997 | R. Couture and P. L’Ecuyer                                   |
| ✅    | [Xorshift](https://en.wikipedia.org/wiki/Xorshift)           | 2003 | G. Marsaglia                                                 |
| ✅    | [A small noncryptographic PRNG (JSF)](https://burtleburtle.net/bob/rand/smallprng.html) | 2007 | Bob Jenkins                                                  |
| ✅    | [SplitMix](http://gee.cs.oswego.edu/dl/papers/oopsla14.pdf) | 2014 | G. L. Steele, D. Lea and C. H. Flood |
| ✅    | [PCG32](https://www.pcg-random.org/) | 2014 | M. E. O'Neill |
| ✅    | [Random Cycle Bit Generator (RCB)](https://github.com/ceorron/cycle-bit-random-number-generator) | 2016 | R. Cookman |
| ✅    | [Mulberry32](https://gist.github.com/tommyettinger/46a874533244883189143505d203312c) | 2017 | Tommy Ettinger                                               |
| ✅    | [Middle-Square Weyl Sequence](https://arxiv.org/abs/1704.00358) | 2017 | B. Widynski |
| ✅    | [xorshiftr+](https://en.wikipedia.org/wiki/Xorshift#xorshiftr+) | 2018 | U. C. Çabuk, Ö. Aydın, and G. Dalkılıç                       |
| ✅    | [Xoroshiro128+](https://en.wikipedia.org/wiki/Xoroshiro128+) | 2018 | D. Blackman, S. Vigna                                        |
| ✅    | [Squares RNG](https://en.wikipedia.org/wiki/Counter-based_random_number_generator#Squares_RNG) | 2020 | B. Widynski                                                  |
| ✅    | [LXM](https://doi.org/10.1145/3485525) | 2021 | G. L. Steele and S. Vigna |
| ✅    | [Collatz-Weyl Generators](https://arxiv.org/abs/2312.17043) | 2023 | T. R. Działa |

## Using a generator

Every generator derives from `TCustomPRNG` in `Holon.PRNG.Core`, takes its seed and
parameters through the constructor, and returns 32 bits from `Next`. Lifetime is
manual: whoever creates a generator frees it, or hands it to `SetDefaultPRNG`.

```pascal
uses
  Holon.PRNG.Core, Holon.PRNG.Xoroshiro128Plus;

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

`Holon.PRNG.Core` also provides `Randomize` and `RandomNumber`, mirroring the RTL's
`Randomize` / `Random`. They run on whichever generator the application installs,
and no unit installs itself:

```pascal
SetDefaultPRNG(TMersenneTwister.Create(12345));  // takes ownership
Randomize;                                        // reseeds from the clock
Writeln(RandomNumber);
```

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

### LCG presets

`TLinearCongruential` carries 22 published parameter sets, selected by index or
by the `LCG_*` constants in `Holon.PRNG.LCG`:

| # | Constant | Source | m | a | c |
| - | -------- | ------ | - | - | - |
| 0 | `LCG_ZX_SPECTRUM` | ZX81 / ZX Spectrum | 2¹⁶+1 | 75 | 0 |
| 1 | `LCG_RANQD1` | ranqd1 (Numerical Recipes) | 2³² | 1664525 | 1013904223 |
| 2 | `LCG_BORLAND_C` | Borland C/C++ | 2³¹ | 22695477 | 1 |
| 3 | `LCG_GLIBC` | glibc / GCC | 2³¹ | 1103515245 | 12345 |
| 4 | `LCG_ANSI_C` | ANSI C | 2³¹ | 1103515245 | 12345 |
| 5 | `LCG_BORLAND_DELPHI` | Borland Delphi | 2³² | 134775813 | 1 |
| 6 | `LCG_TURBO_PASCAL` | Turbo Pascal 4.0 | 2³² | 134775813 | 1 |
| 7 | `LCG_MSVC` | Microsoft Visual / Quick C | 2³¹ | 214013 | 2531011 |
| 8 | `LCG_MS_VB6` | Microsoft VB6 and earlier | 2²⁴ | 1140671485 | 12820163 |
| 9 | `LCG_RTL_UNIFORM` | `RtlUniform`, Native API | 2³¹−1 | −18 | −60 |
| 10 | `LCG_CARBONLIB` | Apple CarbonLib | 2³¹−1 | 16807 | 0 |
| 11 | `LCG_MINSTD_RAND` | C++11 `minstd_rand` | 2³¹−1 | 48271 | 0 |
| 12 | `LCG_MMIX` | `rsixfour.c` (Knuth's MMIX) | 2⁶⁴ | 6364136223846793005 | 9754186451795953191 |
| 13 | `LCG_NEWLIB` | Newlib | 2⁶³ | 6364136223846793005 | 1 |
| 14 | `LCG_MUSL` | Musl | 2⁶⁴ | 6364136223846793005 | 1 |
| 15 | `LCG_VMS` | VMS `MTH$RANDOM` | 2³² | 69069 | 1 |
| 16 | `LCG_JAVA` | `java.util.Random` | 2⁴⁸ | 25214903917 | 11 |
| 17 | `LCG_POSIX` | POSIX | 2⁴⁸ | 25214903917 | 11 |
| 18 | `LCG_RANDOM0` | random0 | 134456 | 8121 | 28411 |
| 19 | `LCG_CC65_ORIGINAL` | cc65 `rand` (original) | 2³² | 16843009 | 826366247 |
| 20 | `LCG_CC65` | cc65 `rand` | 2³² | 16843009 | 3014898611 |
| 21 | `LCG_RANDU` | RANDU | 2³¹ | 65539 | 0 |

Some entries are deliberate duplicates under different names (ANSI C and glibc;
Turbo Pascal and Borland Delphi; POSIX and Java) because the sources cite them
separately. Presets 9–11 and 0 have `c = 0` or a prime modulus, making them
multiplicative rather than mixed generators.

Where a library's published `rand()` also discards low bits, that transform is
part of the preset — the low bits of a power-of-two-modulus LCG have very short
periods, the lowest merely alternating. MSVC and Borland C return 15 bits from
bit 16, Musl 31 bits from bit 33, Newlib 31 bits from bit 32, and Java the top 32
of its 48-bit state. **The Java preset is the bare recurrence**: `java.util.Random`
additionally scrambles the seed on construction, so it will not reproduce that
class's output. Arbitrary parameters can be supplied directly:

```pascal
PRNG := TLinearCongruential.Create(Seed, 1103515245, 12345, 1 shl 31);
```

RANDU is included because it is famously broken — its triples fall on 15 planes —
and it is useful to have something that *should* fail a spectral test.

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

Cryptographic constructions (ChaCha, AES-CTR, ISAAC, Blum–Micali,
Naor–Reingold) are a separate category and out of scope here, with Blum Blum Shub
included above as the classic provable-security example.

## Building and testing

Free Pascal, from the repository root:

```sh
mkdir -p out
fpc -Fu./src -Fu./tests -FE./out -FU./out ./tests/test_mt19937.dpr && ./out/test_mt19937
fpc -Fu./src -FE./out -FU./out ./samples/sample_all.dpr && ./out/sample_all
```

Each generator has a test that checks it against recorded values in
`tests/data/<name>.csv`. Where the algorithm has published test vectors — MINSTD,
MSVC's `rand()`, the ANSI C LCG, and MT19937 seeded with 5489 — those sequences
are the fixture rows, so the suite is anchored to the literature rather than only
to itself.

Delphi project files (`.dproj`) are provided alongside every program.

