# Generators

Many of these are known to be weak and are only included for historical interest. 

| Date        | Generator            | Unit                    | Period           | Validation                        | First proponents        |
| :------------------: | ----------------------- | ----------------------- | :---------------------: | ----------------------- | ----------------------- |
| 1946 | [Middle-square](#middle-square-method) | `Holon.PRNG.MiddleSquare`    | degenerates      | hand-computed vectors, spec       | [J. von Neumann](https://en.wikipedia.org/wiki/John_von_Neumann) |
| 1951 | [Lehmer](#Lehmer--Park–Miller) | `Holon.PRNG.Lehmer`           | 2³¹−2            | **published vectors**             | [D. H. Lehmer](https://en.wikipedia.org/wiki/D._H._Lehmer) |
| 1958 | [LCG](#Linear-congruential-generator-LCG) | `Holon.PRNG.LCG`              | m                | **published vectors**             | W. E. Thomson; A. Rotenberg |
| 1958 | [Lagged Fibonacci](#lagged-fibonacci) | `Holon.PRNG.LFG`              | ≈2⁸⁵             | second implementation             | G. J. Mitchell and D. P. Moore |
| 1965 | [LFSR](#linear-feedback-shift-register) | `Holon.PRNG.LFSR`             | 2³²−1            | second implementation             | R. C. Tausworthe |
| 1986 | [Blum Blum Shub](#blum-blum-shub) 🔒 | `Holon.PRNG.BBS`              | divides λ(λ(M))  | hand-computed vectors             | M. Blum, L. Blum and M. Shub |
| 1989  | [ACORN](#acorn)      | `Holon.PRNG.ACORN`            | grows with order | **published reference code**      | R. S. Wikramaratna |
| 1991 | [MIXMAX](#mixmax)    | `Holon.PRNG.MIXMAX`           | ≈10²⁹⁴           | **reference implementation, run** | G. K. Savvidy and N. G. Ter-Arutyunyan-Savvidy |
| 1991 | [Add-with-carry](#add-with-carry-awc--subtract-with-borrow-swb) | `Holon.PRNG.AWC`              | lag-based        | second implementation             | G. Marsaglia and A. Zaman |
| 1991 | [Subtract-with-borrow](#add-with-carry-awc--subtract-with-borrow-swb) | `Holon.PRNG.SWB`              | lag-based        | second implementation             | G. Marsaglia and A. Zaman |
| 1993    | [KISS](#kiss)        | `Holon.PRNG.KISS`             | ≈2¹²³            | second implementation             | G. Marsaglia |
| 1994 | [Multiply-with-carry](#multiply-with-carry-1994-and-cmwc-1997) | `Holon.PRNG.MWC`              | ≈2⁶²             | second implementation             | G. Marsaglia; C. Koç |
| 1996 | [ISAAC](#isaac-and-isaac-64) 🔒 | `Holon.CSPRNG.ISAAC`          | ≥2⁴⁰, avg 2⁸²⁹⁵  | **reference implementation, run** | Bob Jenkins |
| 1996 | [ISAAC-64](#isaac-and-isaac-64) 🔒 | `Holon.CSPRNG.ISAAC`          | ≥2⁴⁰, avg 2⁸²⁹⁵  | **reference implementation, run** | Bob Jenkins |
| 1998 | [CMWC](#multiply-with-carry-1994-and-cmwc-1997) | `Holon.PRNG.CMWC`             | ≈2¹³¹⁰⁸⁶         | second implementation             | M. Matsumoto and T. Nishimura |
| 1997 | [Mersenne Twister](#mersenne-twister) | `Holon.PRNG.MT19937`          | 2¹⁹⁹³⁷−1         | **published vectors**             | R. Couture and P. L’Ecuyer |
| 2003 | [Xorshift](#xorshift) | `Holon.PRNG.Xorshift`         | 2ⁿ−1             | second implementation             | G. Marsaglia |
| 2007 | [JSF](#jsf--a-small-noncryptographic-prng) | `Holon.PRNG.JSF`              | no proven bound  | second implementation             | Bob Jenkins  |
| 2014 | [SplitMix](#splitmix-2014-steele-lea-and-flood) | `Holon.PRNG.SplitMix`         | 2⁶⁴ exactly      | **published vectors**             | G. L. Steele, D. Lea and C. H. Flood |
| 2014 | [PCG32](#pcg-2014-oneill) | `Holon.PRNG.PCG`              | 2⁶⁴ exactly      | **reference implementation, run** | M. E. O'Neill |
| 2016 | [Random Cycle Bit](#random-cycle-bit-generator-2016-cookman) | `Holon.PRNG.RCB`              | ≥28N claimed     | **reference implementation, run** | R. Cookman |
| 2017 | [Mulberry32](#mulberry32) | `Holon.PRNG.Mulberry32`       | 2³² exactly      | second implementation             | Tommy Ettinger |
| 2017 | [Middle-Square Weyl](#middle-square-weyl-sequence-2017-widynski) | `Holon.PRNG.MSWS`             | 2⁶⁴ exactly      | **published vectors**             | B. Widynski  |
| 2018 | [xorshiftR+](#xorshiftr) | `Holon.PRNG.XorshiftRPlus`   | ≈2¹²⁸            | **algorithm pinned to the paper** | U. C. Çabuk, Ö. Aydın, and G. Dalkılıç |
| 2018 | [Xoroshiro128+](#xoroshiro128) | `Holon.PRNG.Xoroshiro128Plus` | 2¹²⁸−1           | second implementation             | D. Blackman, S. Vigna |
| 2020 | [Squares](#squares)  | `Holon.PRNG.Squares`          | 2⁶⁴ (counter)    | second implementation             | B. Widynski  |
| 2021 | [LXM](#lxm-2021-steele-and-vigna) | `Holon.PRNG.LXM`              | 2⁶⁴(2¹²⁸−1)      | **matches OpenJDK exactly**       | G. L. Steele and S. Vigna |
| 2023 | [Collatz-Weyl](#collatz-weyl-generator-2023-działa) | `Holon.PRNG.CWG`              | ≥2⁶⁴, ~2⁹⁶ used  | algorithm pinned to the paper     | T. R. Działa |

## ISAAC and ISAAC-64

(1996, Bob Jenkins | [paper](https://www.burtleburtle.net/bob/rand/isaac.html) | public domain C in `docs/isaac/`)

`TISAAC` and `TISAAC64`, in `Holon.CSPRNG.ISAAC`, descend from `TCustomCSPRNG`
(not `TCustomPRNG`: the seed is a 256-word block, not a `UInt64`). State is a
256-word table `mm` plus an accumulator `a`, the previous result `b` and a counter
`c`. Each pass rewrites all of `mm` through indirection (`mm[x]` indexed by bits of
the running values) and emits a 256-word block; the counter guarantees no short
cycles. `TISAAC64` is the same structure on 64-bit words with retuned shifts
(21, 5, 12, 33) and a complement in the first step of each group of four; its
native output is `Next64`, with `Next` returning the high 32 bits.

`Create(const ASeed: TISAACSeed)` / `TISAAC64Seed` is Jenkins' `randinit(TRUE)`
exactly: all 256 words are the seed. `Create(ASeed: UInt64)` is a convenience that
expands one value through `SplitMix64`. **That overload is this library's own
choice and matches no published vector.** Results come out of each block from
index 255 downwards, as the reference `rand()` macro does.

*Validation:* `tests/data/isaac.csv` and `isaac64.csv` were generated by compiling
Jenkins' `rand.c` / `isaac64.c` and drawing 700 values (crossing two block
refills) through his own `rand()` macro, for four seeds each: all zero, a single
1, the `randtest.c` text seed, and a full-density seed. The 32-bit driver was
cross-checked against Jenkins' published `randseed.txt` and `randvect.txt`; the
64-bit one against the output of the `main` in `isaac64.c`. The `UInt64`
overload has no reference and rests on the statistical check (mean, per-bit
balance, repeats over 200k draws), which passes for both widths.

All twenty-eight pass the statistical checks, with the range caveats noted below.

## How these are validated

Any generator will produce plausible-looking noise even when it is subtly wrong,
so agreement with a single implementation proves very little. Four independent
kinds of evidence are used here, and each generator's section says which of them
it actually has.

**1. Published test vectors.** Where the literature or a reference
implementation records a specific sequence, that sequence *is* a fixture row in
`tests/data/`, so the suite is pinned to the outside world rather than to itself.
Six generators have this: Lehmer, LCG, Mersenne Twister, MIXMAX, SplitMix and
the Middle-Square Weyl Sequence.

**2. A reference implementation, run.** Four generators are compared value for
value against the original code: MIXMAX against Savvidy's own C release compiled
at N=17, LXM against OpenJDK 25's `L64X128MixRandom`, RCB against Cookman's
C reassembled from its repository, and PCG32 against the sibling `pcg-pascal`
project's own byte-exact port of O'Neill's reference C/C++.

**3. An independent second implementation.** Every fixture was produced by a
Python implementation written separately from the Pascal, working from the
algorithm's published description. The Pascal then has to reproduce it exactly.
Two implementations written from the same spec can still share a
misreading of that spec, so this is corroboration, not proof.

**4. Statistical checks.** 200,000 outputs per generator, checking the mean, the
balance of all 32 bit positions, and repeated consecutive outputs. This is the
only check that tests behaviour rather than agreement, and it is the one that
found the two real bugs described under ACORN and xorshiftR+ below. Run it on
anything new before believing it.

A caveat worth stating plainly: passing 1–3 means the code matches its source;
only 4 says anything about quality, and 200k draws is a smoke test, not
TestU01. Several generators here are of historical interest and are *expected*
to fail serious testing — that is why they are in the table.

# Generator Details

Overview for each algorithm: what it does, what its parameters mean, where it is weak,
date it was introduced, first proponents, and exactly how each one was checked. 

## Middle-square method

(1946, [von Neumann](https://en.wikipedia.org/wiki/John_von_Neumann) | [wiki](https://en.wikipedia.org/wiki/Middle-square_method) | [rosetta](https://rosettacode.org/wiki/Pseudo-random_numbers/Middle-square_method) | [pcg-random](https://www.pcg-random.org/posts/too-big-to-fail.html))

`TMiddleSquare(ASeed, ADigits)`. Square the state, take the middle digits. With
`ADigits = 4`: 1234 → 1522756 → 5227.

Of historical interest only. It has no guaranteed period and every seed
eventually falls into a short cycle or hits zero and stays there. `ADigits` is
capped at 8 because the constructor's real job is keeping `FState * FState`
inside a `UInt64`.

**Range caveat:** output is below `10^ADigits`, not `2³²`, so its values look
small beside the others and any uniformity test assuming a full 32-bit range
will misreport it.

*Validation:* fixture rows computed by hand from the definition, including a row
whose seed exceeds the digit domain. That row is a regression test: `SetSeed`
originally did not reduce the seed, so `Randomize` left an 8-digit generator
holding a full 64-bit value and the first squaring silently overflowed.

## Lehmer / Park–Miller

(1951 [D. H. Lehmer](https://en.wikipedia.org/wiki/D._H._Lehmer), Park–Miller | [wiki](https://en.wikipedia.org/wiki/Lehmer_random_number_generator) ) 

`TLehmer(ASeed, AVariant)`. `x := a·x mod (2³¹−1)`. Variant 0 is MINSTD
(a = 16807), variant 1 the revised constant (a = 48271); C++ exposes these as
`minstd_rand0` and `minstd_rand`. Zero is a fixed point, so `SetSeed` steers off
it.

**Range caveat:** output is below 2³¹−1, so the top bit is always clear.

*Validation:* **published vectors.** Seed 1 with a = 16807 gives 16807,
282475249, 1622650073, 984943658, 1144108930 — the sequence quoted throughout
the Park–Miller literature. Both multipliers are fixture rows.

## Linear congruential generator (LCG)

(1958 W. E. Thomson, A. Rotenberg | [wiki)](https://en.wikipedia.org/wiki/Linear_congruential_generator))

`TLinearCongruential(ASeed, APreset)` or the full
`(ASeed, AA, AC, AModulus, AShift, AOutBits)`. `x := (a·x + c) mod m` — the most
studied generator there is, and the one most often shipped.

**[22 published parameter sets](#LCG-presets)** are built in: everything from the ZX Spectrum through glibc, Turbo Pascal, MSVC,
Java, Musl and Knuth's MMIX, plus RANDU. `AModulus = 0` denotes 2⁶⁴, the one
modulus that will not fit in a `UInt64`.

Two implementation notes. A power-of-two modulus divides 2⁶⁴, so the natural
wraparound of the multiply already agrees with it and only a mask is needed —
which is what lets the 2⁴⁸ and 2⁶⁴ presets work even though `a·x` overflows on
the way. Any other modulus needs a real division, and there the constructor
checks up front that `a·(m−1) + c` cannot overflow.

`AShift` and `AOutBits` model the *output function*, not the recurrence. The low
bits of a power-of-two-modulus LCG have very short periods — the lowest merely
alternates — so real libraries return a slice from higher up: MSVC and Borland C
return 15 bits from bit 16, Musl 31 bits from bit 33, Java the top 32 of its
48-bit state. The Java preset is the bare recurrence; `java.util.Random` also
scrambles the seed on construction, so it will not reproduce that class.

With `c = 0` the generator is multiplicative and zero is absorbing, so `SetSeed`
steers off it.

RANDU is included deliberately as a known-bad generator: its triples fall on 15
planes. It is useful to have something in the collection that *should* fail a
spectral test.

*Validation:* **published vectors**, seven of them, and they are the fixture
rows: MSVC `rand()` after `srand(1)` giving 41, 18467, 6334, 26500, 19169;
RANDU's 65539, 393225, 1769499, 7077969, 26542323; the ANSI C and glibc pair;
ranqd1; and both MINSTD multipliers via the CarbonLib and `minstd_rand` presets.

### LCG presets

`TLinearCongruential` carries 22 published parameter sets, selected by index or
by the `LCG_*` constants in `Holon.PRNG.LCG`:

| #    | Constant             | Source                      | m      | a                   | c                   |
| ---- | -------------------- | --------------------------- | ------ | ------------------- | ------------------- |
| 0    | `LCG_ZX_SPECTRUM`    | ZX81 / ZX Spectrum          | 2¹⁶+1  | 75                  | 0                   |
| 1    | `LCG_RANQD1`         | ranqd1 (Numerical Recipes)  | 2³²    | 1664525             | 1013904223          |
| 2    | `LCG_BORLAND_C`      | Borland C/C++               | 2³¹    | 22695477            | 1                   |
| 3    | `LCG_GLIBC`          | glibc / GCC                 | 2³¹    | 1103515245          | 12345               |
| 4    | `LCG_ANSI_C`         | ANSI C                      | 2³¹    | 1103515245          | 12345               |
| 5    | `LCG_BORLAND_DELPHI` | Borland Delphi              | 2³²    | 134775813           | 1                   |
| 6    | `LCG_TURBO_PASCAL`   | Turbo Pascal 4.0            | 2³²    | 134775813           | 1                   |
| 7    | `LCG_MSVC`           | Microsoft Visual / Quick C  | 2³¹    | 214013              | 2531011             |
| 8    | `LCG_MS_VB6`         | Microsoft VB6 and earlier   | 2²⁴    | 1140671485          | 12820163            |
| 9    | `LCG_RTL_UNIFORM`    | `RtlUniform`, Native API    | 2³¹−1  | −18                 | −60                 |
| 10   | `LCG_CARBONLIB`      | Apple CarbonLib             | 2³¹−1  | 16807               | 0                   |
| 11   | `LCG_MINSTD_RAND`    | C++11 `minstd_rand`         | 2³¹−1  | 48271               | 0                   |
| 12   | `LCG_MMIX`           | `rsixfour.c` (Knuth's MMIX) | 2⁶⁴    | 6364136223846793005 | 9754186451795953191 |
| 13   | `LCG_NEWLIB`         | Newlib                      | 2⁶³    | 6364136223846793005 | 1                   |
| 14   | `LCG_MUSL`           | Musl                        | 2⁶⁴    | 6364136223846793005 | 1                   |
| 15   | `LCG_VMS`            | VMS `MTH$RANDOM`            | 2³²    | 69069               | 1                   |
| 16   | `LCG_JAVA`           | `java.util.Random`          | 2⁴⁸    | 25214903917         | 11                  |
| 17   | `LCG_POSIX`          | POSIX                       | 2⁴⁸    | 25214903917         | 11                  |
| 18   | `LCG_RANDOM0`        | random0                     | 134456 | 8121                | 28411               |
| 19   | `LCG_CC65_ORIGINAL`  | cc65 `rand` (original)      | 2³²    | 16843009            | 826366247           |
| 20   | `LCG_CC65`           | cc65 `rand`                 | 2³²    | 16843009            | 3014898611          |
| 21   | `LCG_RANDU`          | RANDU                       | 2³¹    | 65539               | 0                   |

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

## Lagged Fibonacci 

(1958,  G. J. Mitchell and D. P. Moore | [wiki](https://en.wikipedia.org/wiki/Lagged_Fibonacci_generator))

`TLaggedFibonacci(ASeed, AVariant)`. `x[n] := (x[n−j] + x[n−k]) mod 2³²`, updated
in place over a ring of the k most recent words. Variant 0 uses (k, j) = (55, 24),
variant 1 the shorter (17, 5).

Needs k words of independent state, which an LCG expands the seed into. Fails
tests that look at three-term relations, since it is defined by one.

*Validation:* second implementation, statistical checks.

## Linear-feedback shift register

(1965, R. C. Tausworthe | [wiki](https://en.wikipedia.org/wiki/Linear-feedback_shift_register))

`TLFSR(ASeed, APoly)`, a `TBitPRNG`. Galois form, shifting right: the bit shifted
out is the output, and when it is set the polynomial is XORed back in. The
default polynomial `$80200003` is taps 32, 22, 2, 1 — maximal length, so the
register visits all 2³²−1 non-zero states. All-zero is absorbing, so `SetSeed`
avoids it.

*Validation:* second implementation, statistical checks.

## Blum Blum Shub

(1986, M. Blum, L. Blum and M. Shub | [wiki](https://en.wikipedia.org/wiki/Blum_Blum_Shub))

`TBlumBlumShub(ASeed, AM)` or `(ASeed, P, Q)`, a `TBitPRNG`. `x := x² mod M`,
emitting the parity. Cryptographically secure on the assumption that
factoring M is hard, and correspondingly slow — one bit per modular squaring.

M should be the product of two distinct primes ≡ 3 mod 4. The seed must be
coprime to M: 0 and 1 are fixed points, and a seed sharing a factor with M
collapses onto a short cycle (seed 7 with M = 7·19 alternates 7, 49 forever,
emitting nothing but 1 bits). `SetSeed` advances to the next usable residue
rather than raising, so `Randomize` cannot fail on an unlucky draw.

`MulMod` takes a single multiply when M fits in 32 bits and falls back to
shift-add above that; the constructor rejects M > 2⁶³−1, where the fallback's own
intermediates would overflow.

*Validation:* fixture rows computed by hand from the definition, including the
two degenerate-seed cases. The two `MulMod` paths were also checked against each
other over 1.2M squarings spanning the 32-bit boundary.

## ACORN

(1989, R. S. Wikramaratna | [wiki](https://en.wikipedia.org/wiki/ACORN_PRNG))

`TACORN(ASeed, AOrder)`. A ladder of k+1 values, each level accumulating the one
below it, all mod 2⁶⁰:

```
Y[n][0] := Y[n-1][0]                       (the seed, held constant)
Y[n][m] := (Y[n][m-1] + Y[n-1][m]) mod M   for m = 1..k
```

The output is the top level. Formally proven to converge to k-distributed as the
modulus grows, and it passes current empirical suites with appropriate
parameters — but, as its own literature stresses, only under "a few very
straightforward constraints on the choice of initialisation".

Those constraints are the whole story here. **The first implementation seeded
every level with the same value**, which is a legal initialisation and produced
correct-looking output — but since level *m* advances by level *m−1*, starting
the low levels near zero leaves the top level nearly static for thousands of
steps. It emitted repeated consecutive values. Fixture tests could not see this;
the statistical check found it immediately. Each level now gets its own
SplitMix64 value, with level 0 forced odd.

*Validation:* the recurrence matches the Fortran77 reference published with the
2008 paper. The seeding is this library's own choice, constrained as above.

## MIXMAX

(1991, G. K. Savvidy and N. G. Ter-Arutyunyan-Savvidy | [wiki](https://en.wikipedia.org/wiki/MIXMAX_generator))

`TMIXMAX(ASeed)`. A matrix generator, `V := A·V mod (2⁶¹−1)`, where A is a
Kolmogorov C-system — the design comes out of ergodic theory rather than number
theory, and the mixing is a proven dynamical property of the map. This is the
N = 17 parameter set from the reference release (SPECIALMUL = 36, SPECIAL = 0),
period (p¹⁷−1)/(p−1) ≈ 10²⁹⁴.

The matrix is never formed. One pass carries a running partial sum of the old
entries plus that sum rotated left by 36 bits inside the 61-bit field, which is
what multiplying by m = 2³⁶+1 amounts to. A pass fills the whole vector, so cost
amortises over N draws. `NextRaw` gives the native 61-bit output.

The reference hands out `V[1]` first and never re-reads `V[0]` after a pass; that
is reproduced deliberately, as are its seeding routine (`seed_spbox`) and its
deferred overflow accounting.

**The first implementation was wrong.** It assumed SPECIALMUL = 0 and dropped the
rotate term entirely, which is a different — and much weaker — matrix. It looked
fine statistically. Only the reference source settled it.

*Validation:* **the authors' own C release**, compiled at N=17, produces output
identical to this unit for 2000 consecutive raw 61-bit values across four seeds.
Fixture rows are generated from that binary.

## Add-with-carry (AWC) / Subtract-with-borrow (SWB) 

(1991, G. Marsaglia and A. Zaman)

`TAddWithCarry(ASeed)`, `TSubtractWithBorrow(ASeed)`. Lagged Fibonacci with the
carry (or borrow) out of one step fed into the next: lags r = 24, s = 10, base
2³². SWB is the basis of RANLUX, widely used in particle physics.

Both are done in 32-bit arithmetic, with the carry or borrow detected by
comparison rather than by widening to 64 bits. Each has an equality case (the two
words sum to 2³²−1 with a carry coming in, or are equal with a borrow coming in)
that a random stream meets about once in 2³² steps.

*Validation:* second implementation, statistical checks. Two rows in each fixture
use seeds found by search that reach the equality case within 26 steps.

## KISS

(1993, G. Marsaglia | [wiki](https://en.wikipedia.org/wiki/KISS_(algorithm)))

`TKISS(ASeed)`. The prototypical combination generator: a multiply-with-carry
pair packed into one word, a congruential generator, and a 3-shift xorshift,
summed and XORed together. The components have coprime periods, so combining
them gives roughly 2¹²³ — far beyond any single part. None of the three may start
at zero, so `SetSeed` substitutes Marsaglia's defaults if the seed expansion
produces one.

*Validation:* second implementation, statistical checks.

## Multiply-with-carry (1994) and CMWC (1997)

(G. Marsaglia | [MWC wiki](https://en.wikipedia.org/wiki/Multiply-with-carry) | [CMWC wiki](https://en.wikipedia.org/wiki/Complementary-multiply-with-carry))

`TMultiplyWithCarry(ASeed, AMultiplier)` forms the 64-bit product `a·x + c`,
keeping the low half as the new x and the high half as the new carry. Marsaglia's
a = 4294957665 gives a period near 2⁶².

`TComplementaryMWC(ASeed)` is CMWC4096: the same idea over a 4096-word table,
storing the *complement* of the result, which repairs the lattice structure plain
MWC leaves behind. Period ≈ 2¹³¹⁰⁸⁶.

*Validation:* second implementation, statistical checks.

## Mersenne Twister

(1998, M. Matsumoto and T. Nishimura | [wiki](https://en.wikipedia.org/wiki/Mersenne_Twister))

`TMersenneTwister(ASeed)`. MT19937: a twisted generalised feedback shift register
with a 624-word state, period 2¹⁹⁹³⁷−1, still the most widely used modern PRNG
and the default in Python and R. The state is regenerated in a block by `Twist`,
then tempered one word at a time on the way out — the raw recurrence is poorly
distributed in its low bits and the tempering is what fixes that. Not
cryptographically secure: 624 consecutive outputs reveal the entire state.

*Validation:* **published vectors.** `init_genrand(5489)` — the reference
implementation's own default seed — gives 3499211612, 581869302, 3890346734,
3586334585, 545404204. Seed 1 giving 1791095845 is a fixture row too.

## Xorshift

(2003, G. Marsaglia | [wiki](https://en.wikipedia.org/wiki/Xorshift))

`TXorshift(ASeed, AVariant)`. Repeatedly XOR the state with a shifted copy of
itself. Variant 0 is xorshift32 (13, 17, 5), variant 1 xorshift64 (13, 7, 17),
variant 2 the four-word xorshift128. Fast and tiny, but linear over GF(2), which
is what the later scrambled variants (xorshift+, xoroshiro) exist to disguise.

*Validation:* second implementation, statistical checks.

## JSF — a small noncryptographic PRNG

(2007, Bob Jenkins | [source](https://burtleburtle.net/bob/rand/smallprng.html))

`TJSF(ASeed)`. Four words chase each other through rotations and additions. No
proven period bound, but no cheap way to predict it either, and it is very fast
for its state size. Seeding runs 20 discarded rounds to scatter a weak seed.

*Validation:* second implementation, statistical checks.

## SplitMix (2014, Steele, Lea and Flood)

([paper](http://gee.cs.oswego.edu/dl/papers/oopsla14.pdf))

`TSplitMix64(ASeed, AGamma)`. The state is a plain Weyl sequence — add a fixed
odd gamma — and every bit of quality comes from the output mixer, Stafford's
variant 13 of the MurmurHash3 finaliser. Because nothing feeds back, the period
is exactly 2⁶⁴ for any seed, and the generator can be jumped to any position by
adding a multiple of gamma. That splittability is the point: give each stream its
own odd gamma and they are independent, which is what Java's `SplittableRandom`
does.

It was already present in this library before it was a generator — `SplitMix64`
in `Holon.PRNG.Core` is the same function, used to expand one seed into the wider state
of xoroshiro, MIXMAX, LXM and others. Its mixer is bit-for-bit OpenJDK's
`mixStafford13`.

*Validation:* **published vectors.** Seeded with 0 it produces
`E220A8397B1DCDAF`, `6E789E6AA1B965F4`, `06C45D188009454F` — the reference
splitmix64 sequence — which is a fixture row.

## PCG (2014, O'Neill)

([pcg-random.org](https://www.pcg-random.org/))

`TPCG32(ASeed, AParam)` — `pcg_setseq_64_xsh_rr_32`, PCG's default variant and
the one its own documentation recommends reaching for unless there's a
specific reason not to. A 64-bit LCG advances the state; each output permutes
the *previous* state with an xorshift fold followed by a rotation whose amount
is itself taken from the state's top bits (XSH-RR). That output permutation —
not a longer period or a bigger state — is what gives PCG its statistical
quality over a bare LCG. `AParam` is the stream selector: two generators seeded
identically but with different `AParam` values never produce the same
sequence, because it is folded into the additive constant (forced odd) rather
than the multiplier.

This is one variant out of the 76 the PCG family defines. The rest — including
the 64/128-bit-state families, which lean on an emulated 128-bit integer type
neither FPC nor Delphi has natively — live in the sibling `pcg-pascal` project,
a complete, standalone, spec-exact port kept separate from this collection.

*Validation:* **a reference implementation, run.** `pcg-pascal`'s own `TPCG32`
is itself verified byte-exact against O'Neill's reference C/C++ (`pcg-c` /
`pcg-cpp`). This unit's fixture (`tests/data/pcg32.csv`) was generated by
running that implementation for several seed/stream pairs — including the
42/54 pair from `pcg-pascal/samples/pcg32-demo.dpr` — and copying its output;
this unit reproduces it exactly.

## Random Cycle Bit Generator (2016, Cookman)

([GitHub](https://github.com/ceorron/cycle-bit-random-number-generator))

`TRandomCycleBit(ASeed, AReseed)`. The odd one out here: it operates on a bit
pattern rather than a value. Each pass shifts the input one place left or right,
feeds in a start bit, and XORs the result against the unshifted input. Both the
direction and the fed-in bit are read out of the state itself — bits 11 and 22 of
a 32-bit word — then XORed against the choices made on the previous pass, which
are carried in two flag bits. Three passes are combined per output, two of them
multiplied together and the third XORed in.

`AReseed` enables the generator's own periodic reseed, which only fires once the
32-bit call counter has wrapped, so it is off by default and practically
unreachable.

**A caveat worth knowing.** The reference implementation writes those three
passes as a single C expression, and each pass mutates the shared flags and the
running `last` value. C does not define the order in which the operands of that
expression are evaluated, so the published sequence is strictly speaking
unspecified — a different compiler may legitimately produce a different
generator. This unit fixes the order left to right, which is both the natural
reading and what GCC produces.

*Validation:* **the reference C implementation, run.** Reassembled from the
repository and compiled, it produces output identical to this unit for 500
consecutive values across four seeds.

## Mulberry32

(2017, Tommy Ettinger | [gist](https://gist.github.com/tommyettinger/46a874533244883189143505d203312c))

`TMulberry32(ASeed)`. A 32-bit counter advanced by a fixed odd increment, run
through an avalanche of multiplies and xor-shifts. Because the counter is what
advances, the period is exactly 2³² for every seed — a guarantee most 32-bit
generators cannot make.

*Validation:* second implementation, statistical checks.

## Middle-Square Weyl Sequence (2017, Widynski)

([paper](https://arxiv.org/abs/1704.00358))

`TMiddleSquareWeyl(ASeed, AKey)`. Von Neumann's 1946 method rescued, and the most
satisfying entry in this collection for that reason — the first algorithm here
and this one are the same idea 71 years apart.

```
x *= x;  x += (w += s);  return x = (x >> 32) | (x << 32);
```

Adding a Weyl sequence to the square before taking the middle is what fixes it.
The counter is what advances, so the period is exactly 2⁶⁴ and the short cycles
and absorbing zero that sink the original middle-square method cannot occur. The
final rotate is the "take the middle" step: it brings the low half of the square
into the top word.

The key must be odd, and the published advice is to make every hex nibble
distinct so each 4-bit field of the Weyl sequence changes every step; sparse or
dense constants give visibly poor output for the first few draws. The seed sets
the Weyl counter rather than `x`, which is exactly the jump-ahead the paper
describes — distinct `w` values give non-overlapping streams, whereas seeding `x`
would not, since `x` is squared and 0 and 2³² square alike.

*Validation:* **a published vector**, and an unusual one: the paper demonstrates
a *deliberately weak* key, `s = 0x0000000100000001`, and prints the 13 outputs it
produces. This unit reproduces all 13 exactly, and that sequence is the first
fixture row — a test that pins the arithmetic precisely because the values are
degenerate enough to be printed in full.

## xorshiftR+

(2018, U. C. Çabuk, Ö. Aydın, and G. Dalkılıç | [wiki](https://en.wikipedia.org/wiki/Xorshift#xorshiftr+))

`TXorshiftRPlus(ASeed)`. The **R stands for reduced**: xorshift128+ with step c
cut from `x ^= y ^ (y >> 26)` down to `x ^= y`, dropping a shift and a xor per
number. Aimed at lightweight IoT devices, and reported to pass BigCrush and the
NIST suite outright. This is the paper's variation 3 — of their three candidates,
the one they actually named xorshiftR+: it stores `x + y` but returns `x`,
costing the same as variation 1 while scoring like variation 2.

Note the base is the earlier xorshift128+ with shifts (23, 17), not the
(23, 18, 5) formulation.

**The first implementation read the R as "right" and made every shift a right
shift.** That matrix is singular: bits can only migrate downward, so the top of
the state decays to a constant and some output bits stick at 0 forever. The
statistical check caught it — mean 0.29, with one bit permanently clear.

*Validation:* the algorithm is pinned to the paper (§5.6, whose heading states
the variant as "s[1] = x + y, return x", corroborated by the paper's operation
count of 23 left shifts, 17 right shifts, 2 xors and 1 addition). No published
output sequence exists to compare against, so this rests on the paper plus the
statistical checks rather than on a reference run.

## Xoroshiro128+

(2018, D. Blackman, S. Vigna | [wiki](https://en.wikipedia.org/wiki/Xoroshiro128+))

`TXoroshiro128Plus(ASeed)`. XOR, rotate, shift, rotate over two 64-bit words
(24/16/37), with the output taken before the state advances. Among the fastest
generators on 64-bit CPUs, period 2¹²⁸−1. The lowest bits of the additive output
are weak — Vigna recommends using the high bits for anything sensitive, which is
why `Next` returns the top 32 and `Next64` exposes the whole word. Seeding goes
through SplitMix64 on Vigna's own advice.

*Validation:* second implementation, statistical checks.

## Squares

(2020, B. Widynski | [wiki](https://en.wikipedia.org/wiki/Counter-based_random_number_generator#Squares_RNG))

`TSquares(ASeed, AKey)`. Counter-based: nothing carries between calls except the
counter. Each output is four rounds of squaring and 32-bit rotation applied to
`counter · key`, so any output can be computed directly from its index without
stepping through the ones before it — `ValueAt` exposes that. It is a
counter-based descendant of the middle-square Weyl sequence generator, which
makes it a distant relative of the first entry in this file.

The key should be an odd 64-bit constant with well-mixed nibbles; a weak key
weakens the output.

*Validation:* second implementation, statistical checks.

## LXM (2021, Steele and Vigna)

([paper](https://doi.org/10.1145/3485525))

`TLXM(ASeed)`. The L64X128Mix member of the family, and the backbone of
`java.util.random` in Java 17. Three parts, as the name says:

- **L** — a 64-bit LCG, short-period but perfectly regular
- **X** — a xoroshiro128 xor-based generator, period coprime to it
- **M** — a mixing function, Lea's 64-bit finaliser, over the sum of the two

Neither subgenerator is good enough alone: the LCG's low bits are weak and the
xor generator is linear. But their periods are coprime, so the combined period is
2⁶⁴(2¹²⁸−1), and the mixer hides the structure of both. Each instance also carries
its own odd additive parameter, which is what makes the family cheaply splittable
into independent streams. The result is computed from the state *before* either
subgenerator advances, so the two updates can overlap with it.

Seeding follows Java's own single-argument constructor exactly.

*Validation:* **matches OpenJDK 25 exactly.** Output is identical to
`RandomGeneratorFactory.of("L64X128MixRandom")` for 500 consecutive 64-bit values
across four seeds, seeding included.

## Collatz-Weyl Generator (2023, Działa)

([paper](https://arxiv.org/abs/2312.17043))

`TCollatzWeyl(ASeed)`. The 64-bit member of the family:

```
x = (x >> 1) * ((a += x) | 1) ^ (weyl += s);   return a >> 48 ^ x;
```

The `x` and `a` substates form a chaotic non-invertible map generalising the
Collatz mapping — the shift-and-odd-multiply is "3n+1 or n/2" made arithmetic.
Chaotic maps of that kind risk falling into short cycles, so a Weyl sequence is
XORed in, guaranteeing a minimum period of 2⁶⁴ wherever the chaotic part wanders;
repeats are not expected before about 2⁹⁶ outputs. Every odd increment `s` starts
a distinct stream, which is how the family is parameterised.

*Validation:* the update and output expressions are transcribed verbatim from the
paper, and the only constraint it places on the state — that `s` be odd — is
enforced. No published output sequence exists to compare against, so like
xorshiftR+ this rests on the paper plus the statistical checks. The seeding is
this library's own choice.
