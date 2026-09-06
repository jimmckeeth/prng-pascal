# PRNG Object Pascal

A collection of **P**seudoRandom **N**umber Generators (PRNG) in Object Pascal for Delphi and Free Pascal.

[**GENERATORS.md**](GENERATORS.md) describes each algorithm and exactly how it was validated.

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
| ✅    | [Mulberry32](https://gist.github.com/tommyettinger/46a874533244883189143505d203312c) | 2017 | Tommy Ettinger                                               |
| ✅    | [xorshiftr+](https://en.wikipedia.org/wiki/Xorshift#xorshiftr+) | 2018 | U. C. Çabuk, Ö. Aydın, and G. Dalkılıç                       |
| ✅    | [Xoroshiro128+](https://en.wikipedia.org/wiki/Xoroshiro128+) | 2018 | D. Blackman, S. Vigna                                        |
| ✅    | [Squares RNG](https://en.wikipedia.org/wiki/Counter-based_random_number_generator#Squares_RNG) | 2020 | B. Widynski                                                  |

## Using a generator

Every generator derives from `TCustomPRNG` in `prng.core`, takes its seed and
parameters through the constructor, and returns 32 bits from `Next`. Lifetime is
manual: whoever creates a generator frees it, or hands it to `SetDefaultPRNG`.

```pascal
uses
  prng.core, prng.xoroshiro128plus;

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

`prng.core` also provides `Randomize` and `RandomNumber`, mirroring the RTL's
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
| Middle-square | `prng.middle_square` | `TMiddleSquare` |
| Lehmer | `prng.lehmer` | `TLehmer` |
| Linear congruential | `prng.lcg` | `TLinearCongruential` |
| Lagged Fibonacci | `prng.lfg` | `TLaggedFibonacci` |
| Linear-feedback shift register | `prng.lfsr` | `TLFSR` |
| Blum Blum Shub | `prng.bbs` | `TBlumBlumShub` |
| ACORN | `prng.acorn` | `TACORN` |
| MIXMAX | `prng.mixmax` | `TMIXMAX` |
| Add-with-carry | `prng.awc` | `TAddWithCarry` |
| Subtract-with-borrow | `prng.swb` | `TSubtractWithBorrow` |
| KISS | `prng.kiss` | `TKISS` |
| Multiply-with-carry | `prng.mwc` | `TMultiplyWithCarry` |
| Complementary multiply-with-carry | `prng.cmwc` | `TComplementaryMWC` |
| Mersenne Twister | `prng.mt19937` | `TMersenneTwister` |
| Xorshift | `prng.xorshift` | `TXorshift` |
| JSF | `prng.jsf` | `TJSF` |
| Mulberry32 | `prng.mulberry32` | `TMulberry32` |
| xorshiftr+ | `prng.xorshiftr_plus` | `TXorshiftRPlus` |
| Xoroshiro128+ | `prng.xoroshiro128plus` | `TXoroshiro128Plus` |
| Squares | `prng.squares` | `TSquares` |

## Not yet implemented

Measured against Wikipedia's [List of random number
generators](https://en.wikipedia.org/wiki/List_of_random_number_generators), the
table above covers every entry from 1946 to 2020 except the following. Park–Miller
(1988) is not listed here because it is already covered: it is `TLehmer`, whose two
variants are C++'s `minstd_rand0` and `minstd_rand`.

| Generator | Date | Notes |
| --------- | ---- | ----- |
| Wichmann–Hill | 1982 | Three combined LCGs. Excel's `RAND`, and Python's default through 2.2. |
| Rule 30 | 1983 | Cellular automaton; the odd one out structurally. |
| Inversive congruential (ICG) | 1986 | Uses modular inverses, so it has no lattice structure. |
| Maximally periodic reciprocals | 1992 | Number-theoretic. Never used in practice. |
| WELL | 2006 | An LFSR relative of MT, fixing MT's recovery from poor state. |
| SFC | 2010 | Small Fast Chaotic; a close cousin of JSF, already present. |
| ARS / Threefry / Philox | 2011 | Counter-based, derived from AES and Threefish. Philox is a natural companion to Squares. |
| WELLDOC | 2013 | Based on infinite words. |
| SplitMix | 2014 | **Already present as a primitive** — `SplitMix64` in `prng.core` seeds the wide generators. Only needs wrapping as a `TCustomPRNG`. |
| PCG | 2014 | An LCG plus an output permutation. |
| RCB | 2016 | Random Cycle Bit generator. |
| Middle-Square Weyl Sequence | 2017 | Widynski's predecessor to Squares, and a direct descendant of the 1946 entry. |
| MELG-64 | 2018 | 64-bit maximally equidistributed, Mersenne-prime period. |
| LXM | 2021 | LCG + xorshift + MurmurHash3 mixer. In Java 17. |
| Collatz–Weyl | 2023 | Chaotic counter-based, multi-stream. |
| xorwow | 2003 | Marsaglia's xorshift plus a Weyl sequence; the CUDA cuRAND default. |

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

