# Generators

Many of these are known to be weak and are only included for historical interest. 

| Generator            | Unit                    | Period           | Validation                        |
| -------------------- | ----------------------- | ---------------- | --------------------------------- |
| Middle-square        | `prng.middle_square`    | degenerates      | hand-computed vectors, spec       |
| Lehmer               | `prng.lehmer`           | 2³¹−2            | **published vectors**             |
| LCG                  | `prng.lcg`              | m                | **published vectors**             |
| Lagged Fibonacci     | `prng.lfg`              | ≈2⁸⁵             | second implementation             |
| LFSR                 | `prng.lfsr`             | 2³²−1            | second implementation             |
| Blum Blum Shub       | `prng.bbs`              | divides λ(λ(M))  | hand-computed vectors             |
| ACORN                | `prng.acorn`            | grows with order | **published reference code**      |
| MIXMAX               | `prng.mixmax`           | ≈10²⁹⁴           | **reference implementation, run** |
| Add-with-carry       | `prng.awc`              | lag-based        | second implementation             |
| Subtract-with-borrow | `prng.swb`              | lag-based        | second implementation             |
| KISS                 | `prng.kiss`             | ≈2¹²³            | second implementation             |
| Multiply-with-carry  | `prng.mwc`              | ≈2⁶²             | second implementation             |
| CMWC                 | `prng.cmwc`             | ≈2¹³¹⁰⁸⁶         | second implementation             |
| Mersenne Twister     | `prng.mt19937`          | 2¹⁹⁹³⁷−1         | **published vectors**             |
| Xorshift             | `prng.xorshift`         | 2ⁿ−1             | second implementation             |
| JSF                  | `prng.jsf`              | no proven bound  | second implementation             |
| Mulberry32           | `prng.mulberry32`       | 2³² exactly      | second implementation             |
| xorshiftR+           | `prng.xorshiftr_plus`   | ≈2¹²⁸            | **algorithm pinned to the paper** |
| Xoroshiro128+        | `prng.xoroshiro128plus` | 2¹²⁸−1           | second implementation             |
| Squares              | `prng.squares`          | 2⁶⁴ (counter)    | second implementation             |

All twenty pass the statistical checks, with the two range caveats noted below.

## How these are validated

Any generator will produce plausible-looking noise even when it is subtly wrong,
so agreement with a single implementation proves very little. Four independent
kinds of evidence are used here, and each generator's section says which of them
it actually has.

**1. Published test vectors.** Where the literature or a reference
implementation records a specific sequence, that sequence *is* a fixture row in
`tests/data/`, so the suite is pinned to the outside world rather than to itself.
Four generators have this: Lehmer, LCG, Mersenne Twister, and MIXMAX.

**2. A reference implementation, run.** For MIXMAX the authors' own C release is
compiled at N=17 and its output compared value for value.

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

## [Middle-square method](https://en.wikipedia.org/wiki/Middle-square_method) 

(1946, [von Neumann](https://en.wikipedia.org/wiki/John_von_Neumann))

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

## [Lehmer / Park–Miller](https://en.wikipedia.org/wiki/Lehmer_random_number_generator) 

(1951 [D. H. Lehmer](https://en.wikipedia.org/wiki/D._H._Lehmer), Park–Miller) 

`TLehmer(ASeed, AVariant)`. `x := a·x mod (2³¹−1)`. Variant 0 is MINSTD
(a = 16807), variant 1 the revised constant (a = 48271); C++ exposes these as
`minstd_rand0` and `minstd_rand`. Zero is a fixed point, so `SetSeed` steers off
it.

**Range caveat:** output is below 2³¹−1, so the top bit is always clear.

*Validation:* **published vectors.** Seed 1 with a = 16807 gives 16807,
282475249, 1622650073, 984943658, 1144108930 — the sequence quoted throughout
the Park–Miller literature. Both multipliers are fixture rows.

## [Linear congruential generator (LCG)](https://en.wikipedia.org/wiki/Linear_congruential_generator)

(1958, W. E. Thomson; A. Rotenberg)

`TLinearCongruential(ASeed, APreset)` or the full
`(ASeed, AA, AC, AM, AShift)`. `x := (a·x + c) mod m`. Presets: 0 Numerical
Recipes, 1 ANSI C / glibc `TYPE_0`, 2 MSVC `rand()`.

The low bits of a power-of-two-modulus LCG have very short periods — the lowest
bit alternates. That is why MSVC returns bits 16–30 rather than the whole state,
which `AShift` exists to model.

*Validation:* **published vectors.** MSVC `rand()` after `srand(1)` gives 41,
18467, 6334, 26500, 19169 — probably the most widely recognised PRNG output in
existence. The ANSI C and Numerical Recipes presets are pinned to their
documented first outputs too.

## [Lagged Fibonacci](https://en.wikipedia.org/wiki/Lagged_Fibonacci_generator) 

(1958,  G. J. Mitchell and D. P. Moore)

`TLaggedFibonacci(ASeed, AVariant)`. `x[n] := (x[n−j] + x[n−k]) mod 2³²`, updated
in place over a ring of the k most recent words. Variant 0 uses (k, j) = (55, 24),
variant 1 the shorter (17, 5).

Needs k words of independent state, which an LCG expands the seed into. Fails
tests that look at three-term relations, since it is defined by one.

*Validation:* second implementation, statistical checks.

## [Linear-feedback shift register](https://en.wikipedia.org/wiki/Linear-feedback_shift_register) 

(1965, R. C. Tausworthe)

`TLFSR(ASeed, APoly)`, a `TBitPRNG`. Galois form, shifting right: the bit shifted
out is the output, and when it is set the polynomial is XORed back in. The
default polynomial `$80200003` is taps 32, 22, 2, 1 — maximal length, so the
register visits all 2³²−1 non-zero states. All-zero is absorbing, so `SetSeed`
avoids it.

*Validation:* second implementation, statistical checks.

## [Blum Blum Shub](https://en.wikipedia.org/wiki/Blum_Blum_Shub) 

(1986, M. Blum, L. Blum and M. Shub)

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

## [ACORN](https://en.wikipedia.org/wiki/ACORN_PRNG) 

(1989, R. S. Wikramaratna)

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

## [MIXMAX](https://en.wikipedia.org/wiki/MIXMAX_generator) 

(1991, G. K. Savvidy and N. G. Ter-Arutyunyan-Savvidy)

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

Both are done in 64-bit arithmetic so the carry out of 32 bits is observable;
SWB widens before comparing so the borrow is decided without wrapping.

*Validation:* second implementation, statistical checks.

## [KISS](https://en.wikipedia.org/wiki/KISS_(algorithm)) 

(1993, G. Marsaglia)

`TKISS(ASeed)`. The prototypical combination generator: a multiply-with-carry
pair packed into one word, a congruential generator, and a 3-shift xorshift,
summed and XORed together. The components have coprime periods, so combining
them gives roughly 2¹²³ — far beyond any single part. None of the three may start
at zero, so `SetSeed` substitutes Marsaglia's defaults if the seed expansion
produces one.

*Validation:* second implementation, statistical checks.

## [Multiply-with-carry](https://en.wikipedia.org/wiki/Multiply-with-carry) (1994) and [CMWC](https://en.wikipedia.org/wiki/Complementary-multiply-with-carry) (1997)

`TMultiplyWithCarry(ASeed, AMultiplier)` forms the 64-bit product `a·x + c`,
keeping the low half as the new x and the high half as the new carry. Marsaglia's
a = 4294957665 gives a period near 2⁶².

`TComplementaryMWC(ASeed)` is CMWC4096: the same idea over a 4096-word table,
storing the *complement* of the result, which repairs the lattice structure plain
MWC leaves behind. Period ≈ 2¹³¹⁰⁸⁶.

*Validation:* second implementation, statistical checks.

## [Mersenne Twister](https://en.wikipedia.org/wiki/Mersenne_Twister) 

(1998, M. Matsumoto and T. Nishimura)

`TMersenneTwister(ASeed)`. MT19937: a twisted generalised feedback shift register
with a 624-word state, period 2¹⁹⁹³⁷−1, still the most widely used modern PRNG
and the default in Python and R. The state is regenerated in a block by `Twist`,
then tempered one word at a time on the way out — the raw recurrence is poorly
distributed in its low bits and the tempering is what fixes that. Not
cryptographically secure: 624 consecutive outputs reveal the entire state.

*Validation:* **published vectors.** `init_genrand(5489)` — the reference
implementation's own default seed — gives 3499211612, 581869302, 3890346734,
3586334585, 545404204. Seed 1 giving 1791095845 is a fixture row too.

## [Xorshift](https://en.wikipedia.org/wiki/Xorshift) 

(2003, G. Marsaglia)

`TXorshift(ASeed, AVariant)`. Repeatedly XOR the state with a shifted copy of
itself. Variant 0 is xorshift32 (13, 17, 5), variant 1 xorshift64 (13, 7, 17),
variant 2 the four-word xorshift128. Fast and tiny, but linear over GF(2), which
is what the later scrambled variants (xorshift+, xoroshiro) exist to disguise.

*Validation:* second implementation, statistical checks.

## [JSF — a small noncryptographic PRNG](https://burtleburtle.net/bob/rand/smallprng.html) 

(2007, Bob Jenkins)

`TJSF(ASeed)`. Four words chase each other through rotations and additions. No
proven period bound, but no cheap way to predict it either, and it is very fast
for its state size. Seeding runs 20 discarded rounds to scatter a weak seed.

*Validation:* second implementation, statistical checks.

## [Mulberry32](https://gist.github.com/tommyettinger/46a874533244883189143505d203312c) 

(2017, Tommy Ettinger)

`TMulberry32(ASeed)`. A 32-bit counter advanced by a fixed odd increment, run
through an avalanche of multiplies and xor-shifts. Because the counter is what
advances, the period is exactly 2³² for every seed — a guarantee most 32-bit
generators cannot make.

*Validation:* second implementation, statistical checks.

## [xorshiftR+](https://en.wikipedia.org/wiki/Xorshift#xorshiftr+) 

(2018, U. C. Çabuk, Ö. Aydın, and G. Dalkılıç)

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

## [Xoroshiro128+](https://en.wikipedia.org/wiki/Xoroshiro128+) 

(2018, D. Blackman, S. Vigna)

`TXoroshiro128Plus(ASeed)`. XOR, rotate, shift, rotate over two 64-bit words
(24/16/37), with the output taken before the state advances. Among the fastest
generators on 64-bit CPUs, period 2¹²⁸−1. The lowest bits of the additive output
are weak — Vigna recommends using the high bits for anything sensitive, which is
why `Next` returns the top 32 and `Next64` exposes the whole word. Seeding goes
through SplitMix64 on Vigna's own advice.

*Validation:* second implementation, statistical checks.

## [Squares](https://en.wikipedia.org/wiki/Counter-based_random_number_generator#Squares_RNG) 

(2020, B. Widynski)

`TSquares(ASeed, AKey)`. Counter-based: nothing carries between calls except the
counter. Each output is four rounds of squaring and 32-bit rotation applied to
`counter · key`, so any output can be computed directly from its index without
stepping through the ones before it — `ValueAt` exposes that. It is a
counter-based descendant of the middle-square Weyl sequence generator, which
makes it a distant relative of the first entry in this file.

The key should be an odd 64-bit constant with well-mixed nibbles; a weak key
weakens the output.

*Validation:* second implementation, statistical checks.
