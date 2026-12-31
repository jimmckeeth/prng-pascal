# Benchmark results

Results from [`prng_bench`](cli/README.md), all with seed 12345 and the `next32`, `next64` and
`init` kinds, saved with `--md-file`. The Windows runs use `--thorough` (9 samples of about 250 ms
each); the Linux runs use the default (5 samples of about 100 ms). The program, its options and a
full explanation of the columns are in [`cli/README.md`](cli/README.md). This page compares the runs
side by side.

## The reports

| Report | Compiler | Target | OS | Optimization | Samples |
|--------|----------|--------|----|:------------:|---------|
| [Win32dcc](Win32dcc.md) | Delphi 13 (37.0) | i386-Win (32-bit) | Win 11 25H2 | on | 9 x 250 ms |
| [Win64dcc](Win64dcc.md) | Delphi 13 (37.0) | x86_64-Win | Win 11 25H2 | on | 9 x 250 ms |
| [Win64fpc](Win64fpc.md) | Free Pascal 3.2.2 | x86_64-Win64 | Win 11 25H2 | `-O3` | 9 x 250 ms |
| [Linux64dcc](Linux64dcc.md) | Delphi 13 (37.0) | x86_64-Linux | Linux Kernel 6.8 | on | 5 x 100 ms |
| [Linux64fpc](Linux64fpc.md) | Free Pascal 3.2.2 | x86_64-Linux | Linux Kernel 6.8 | `-O3` | 5 x 100 ms |
| [Win32oxy](Win32oxy.md) | Oxygene, Elements 14 (Island, LLVM) | i386-Win (32-bit) | Win 11 25H2 | on | 9 x 250 ms |
| [Win64oxy](Win64oxy.md) | Oxygene, Elements 14 (Island, LLVM) | x86_64-Win | Win 11 25H2 | on | 9 x 250 ms |
| [Linux64oxy](Linux64oxy.md) | Oxygene, Elements 14 (Island, LLVM) | x86_64-Linux | Linux Kernel 6.8 | on | 5 x 100 ms |

The Oxygene reports come from `src/oxygene/prng_bench.elements`; its header has no OS line or CPU feature flags because
the Island RTL does not expose them. [`results.csv`](results.csv) holds every figure from all eight reports plus the
`bench_prng` and `bench_calls` runs (see `call-paths/`); `make_tables.py` regenerates it and the side-by-side tables below.

Every run reports the same CPU: an AMD Ryzen 5 3600 (Zen 2, family 23 model 113) with AVX2, BMI2,
AES-NI, SHA and RDRAND. The logical processor counts differ: 6 on Windows (in a VM), 12 under Delphi on Linux,
and 1 under FPC on Linux, which is what FPC 3.2's `TThread.ProcessorCount` reports there rather than
what the machine has. The benchmark is single-threaded, so the count does not affect the figures.

## Summary

- **On 64-bit targets the fast generators cost little more than the call.** SplitMix, Mulberry32,
  xorshiftr+, Squares, JSF, PCG32 and Xoroshiro128+ all land within about 1 ns of *Baseline
  (counter)*, a `Next` that only increments a field, on Linux, and within 1.5 ns on Windows
  (Squares under Delphi Win64 is the one at 2 ns). At that point the virtual call and the timing
  loop are most of the cost, and the choice between them is about quality, not speed.
- **SplitMix is the fastest 32-bit draw on three of the four 64-bit runs** (2.1 to 2.6 ns). Under
  FPC on Windows, Squares edges it out (2.66 ns against 2.79). On Win32 SplitMix falls to 10.7 ns,
  and Mulberry32 (3.94 ns) is the fastest there.
- **`Next64` doubles the output for about the same price.** xorshiftr+ gives 8 bytes in 0.88 ns
  under Delphi on Linux (9.1 GB/s) and 1.34 ns under FPC on Windows, and SplitMix does 1.2 to 1.4 ns
  under both 64-bit FPC builds. Only six generators have a native 64-bit output; the
  [`next64`](#next64-ns-per-call) table has no baseline row, so compare its rows with each other.
- **Win32 is where the library pays.** Generators with 64-bit state or 64-bit arithmetic are 2 to 5
  times slower than on Win64 (Squares 23.9 ns against 4.68, LXM 18.9 against 4.78, SplitMix 10.7
  against 2.55), and middle-square, which divides by a 64-bit value, takes 221 ns against 20. Pure
  32-bit generators such as Mulberry32, xorshift32 and KISS barely change. [Why Win32 and Win64 rank
  things differently](cli/README.md#why-win32-and-win64-rank-things-differently) explains it.
- **`vs RTL` means something different per compiler.** Delphi's `Random` is a 32-bit LCG at 2.8 to
  4.2 ns on every target; only Mulberry32 beats it on Win32, and it sits in the upper half on 64-bit.
  FPC's `Random` is MT19937 at 5.0 ns (Linux) and 7.0 ns (Windows), so about two thirds of the
  entries in the FPC reports show `vs RTL` above 1. Compare the `ns/op` columns across reports, not
  `vs RTL`.
- **Delphi and FPC trade places by OS.** On Linux the fast tier is within about 10% between the
  compilers, and FPC falls behind on MT19937, LXM, CMWC, ACORN, MIXMAX (3.51 ns Delphi, 5.44 FPC) and
  Subtract-with-borrow (3.10 against 7.88). On Windows FPC is ahead on most rows, by up to 2.8 times
  on `next64` (xorshiftr+ 1.34 ns against 3.72); Delphi keeps SplitMix's `next32`, MWC, ACORN, RCB
  and LFSR.
- **Creating a generator is dominated by its state size.** Small-state generators cost about the
  same as creating and freeing an empty object (the baseline's `init` row, 39 to 103 ns). The large
  tables cost microseconds: MT19937 (624 words) 1.3 to 5.0 µs, ISAAC and ISAAC-64 (256 words) 1.9
  to 9.5 µs, CMWC (4096 words) 11 to 18 µs. Reuse those rather than creating one per task. FPC's
  `init` RTL row is slow for the same reason: setting `RandSeed` rebuilds MT19937's table.
- **The slow ones are slow by design.** Blum Blum Shub (6 to 20 µs per 32 bits) does a 64-bit
  modular squaring per output bit, LFSR steps 32 times per call, and RCB and middle-square are
  historical or reference algorithms. None of them is a candidate where speed matters.
- **The Linux runs are far steadier, and more samples did not change that.** The median `+/-%` is
  0.6% and 1.0% on Linux. On Windows it is 12% to 14%, even with `--thorough`, so the spread comes
  from the Windows VM rather than the sample count. A gap under about 15% between two Windows
  rows is not a reliable ranking. The VM likely also explains why the same compilers are slower on
  Windows than on Linux across the board (Delphi's baseline is 2.54 ns on Win64 against 1.99 on Linux64), so compare
  compilers within one OS, not across them.

## Side by side

Median nanoseconds per call (lower is faster). Rows are ordered by the geometric mean across the eight runs. **Bold** marks the fastest entry in each column, not counting the baseline. The Oxygene columns are the same library built with RemObjects Oxygene on the Elements Island back end; see [`src/oxygene`](../../src/oxygene/README.md).

### `next32` (ns per call)

| Generator | Year | [Delphi Win32](Win32dcc.md) | [Oxygene Win32](Win32oxy.md) | [Delphi Win64](Win64dcc.md) | [FPC Win64](Win64fpc.md) | [Oxygene Win64](Win64oxy.md) | [Delphi Linux64](Linux64dcc.md) | [FPC Linux64](Linux64fpc.md) | [Oxygene Linux64](Linux64oxy.md) |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Baseline (counter) |  | 2.47 | 2.63 | 2.54 | 2.07 | 2.19 | 1.99 | 1.73 | 1.98 |
| Mulberry32 | 2017 | **3.94** | **3.68** | 3.30 | 2.89 | 2.83 | 2.21 | 2.31 | 2.26 |
| SplitMix | 2014 | 10.7 | 7.25 | **2.55** | 2.79 | **2.51** | **2.13** | **2.14** | **2.21** |
| xorshiftr+ | 2018 | 7.41 | 5.66 | 3.89 | 3.39 | 2.98 | 2.55 | 2.55 | 2.70 |
| Lagged Fibonacci (55,24) | 1958 | 4.45 | 5.20 | 3.75 | 3.50 | 3.72 | 2.91 | 3.05 | 3.15 |
| PCG32 | 2014 | 9.31 | 4.87 | 3.41 | 3.46 | 3.29 | 2.72 | 2.80 | 2.80 |
| Xorshift (xorshift32) | 2003 | 4.48 | 3.82 | 4.72 | 4.14 | 3.46 | 3.21 | 3.30 | 3.20 |
| JSF | 2007 | 5.98 | 4.26 | 3.90 | 3.44 | 4.99 | 2.72 | 2.75 | 3.36 |
| Multiply-with-carry | 1994 | 7.72 | 4.13 | 3.99 | 4.45 | 3.01 | 2.81 | 3.18 | 2.82 |
| Mersenne Twister (MT19937) | 1998 | 4.91 | 4.28 | 5.96 | 4.56 | 3.05 | 2.95 | 3.63 | 2.74 |
| Middle-Square Weyl | 2017 | 8.09 | 5.02 | 3.95 | 3.48 | 3.92 | 2.96 | 3.02 | 3.52 |
| Add-with-carry | 1991 | 5.83 | 6.03 | 4.77 | 3.73 | 4.06 | 2.93 | 3.07 | 3.25 |
| KISS | 1993 | 4.54 | 5.55 | 4.75 | 4.36 | 4.11 | 3.39 | 3.45 | 3.54 |
| RTL Random (Integer) |  | 4.16 | 4.77 | 3.49 | 6.96 | 4.17 | 2.77 | 5.03 | 3.48 |
| LCG (ranqd1) | 1958 | 9.72 | 6.16 | 4.97 | 3.65 | 3.45 | 3.00 | 3.03 | 2.98 |
| CMWC (4096) | 1997 | 8.78 | 6.86 | 4.61 | 4.57 | 3.25 | 2.86 | 3.42 | 2.93 |
| Collatz-Weyl (CWG64) | 2023 | 8.88 | 6.59 | 4.07 | 3.96 | 3.73 | 3.26 | 3.27 | 3.49 |
| Xoroshiro128+ | 2018 | 11.1 | 8.20 | 4.18 | 3.21 | 4.36 | 2.76 | 2.88 | 3.50 |
| Lehmer (MINSTD 16807) | 1951 | 8.75 | 7.12 | 4.08 | 3.86 | 4.23 | 3.64 | 3.09 | 3.49 |
| Squares | 2020 | 23.9 | 9.82 | 4.68 | **2.66** | 4.43 | 2.56 | 2.29 | 3.89 |
| LXM (L64X128Mix) | 2021 | 18.9 | 13.1 | 4.78 | 3.82 | 5.19 | 3.24 | 3.81 | 4.09 |
| MIXMAX (N=17) | 1991 | 19.8 | 9.35 | 6.49 | 5.52 | 4.48 | 3.51 | 5.44 | 3.86 |
| Subtract-with-borrow | 1991 | 14.2 | 5.17 | 10.2 | 10.2 | 4.12 | 3.10 | 7.88 | 3.47 |
| ISAAC | 1996 | 9.71 | 7.15 | 8.27 | 7.77 | 6.16 | 6.12 | 6.32 | 5.10 |
| ISAAC-64 | 1996 | 16.2 | 7.06 | 8.90 | 9.09 | 5.20 | 6.17 | 7.15 | 5.08 |
| RTL Random (Float) |  | 15.5 | 8.77 | 3.55 | 6.79 | 7.62 | 6.12 | 18.1 | 6.43 |
| ACORN (order 10) | 1989 | 22.5 | 19.0 | 11.0 | 13.9 | 9.84 | 5.61 | 9.42 | 6.88 |
| RCB | 2016 | 44.9 | 20.5 | 28.8 | 31.6 | 16.3 | 16.3 | 24.8 | 20.8 |
| Middle-square (8 digits) | 1946 | 221 | 225 | 19.6 | 17.4 | 16.7 | 14.4 | 14.0 | 14.3 |
| LFSR | 1965 | 50.8 | 40.8 | 59.6 | 66.7 | 38.0 | 35.4 | 48.1 | 34.9 |
| Blum Blum Shub (64-bit M) | 1986 | 19,596 | 16,321 | 7,046 | 7,881 | 10,592 | 9,033 | 6,020 | 8,809 |

The RTL rows are a different generator per compiler: Delphi's is a 32-bit LCG, FPC's is MT19937, and Oxygene's is the Elements RTL `Random` class.

### `next64` (ns per call)

| Generator | Year | [Delphi Win32](Win32dcc.md) | [Oxygene Win32](Win32oxy.md) | [Delphi Win64](Win64dcc.md) | [FPC Win64](Win64fpc.md) | [Oxygene Win64](Win64oxy.md) | [Delphi Linux64](Linux64dcc.md) | [FPC Linux64](Linux64fpc.md) | [Oxygene Linux64](Linux64oxy.md) |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| SplitMix | 2014 | 9.93 | **1.40** | **2.73** | 1.41 | 1.43 | 1.16 | **1.22** | 1.16 |
| xorshiftr+ | 2018 | **7.19** | 3.71 | 3.72 | **1.34** | **1.04** | **0.88** | 2.31 | **0.91** |
| Collatz-Weyl (CWG64) | 2023 | 8.23 | 3.88 | 3.94 | 2.12 | 1.77 | 1.56 | 2.14 | 1.56 |
| Xoroshiro128+ | 2018 | 9.32 | 5.44 | 3.68 | 1.80 | 2.01 | 1.08 | 2.59 | 1.64 |
| LXM (L64X128Mix) | 2021 | 19.7 | 8.30 | 4.11 | 4.16 | 2.79 | 3.13 | 3.21 | 2.38 |
| ISAAC-64 | 1996 | 14.6 | 5.37 | 8.88 | 8.65 | 3.78 | 6.18 | 6.38 | 3.53 |

### `init`: create, seed, draw once, free (ns)

<details>
<summary>All generators</summary>

| Generator | Year | [Delphi Win32](Win32dcc.md) | [Oxygene Win32](Win32oxy.md) | [Delphi Win64](Win64dcc.md) | [FPC Win64](Win64fpc.md) | [Oxygene Win64](Win64oxy.md) | [Delphi Linux64](Linux64dcc.md) | [FPC Linux64](Linux64fpc.md) | [Oxygene Linux64](Linux64oxy.md) |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Baseline (counter) |  | 68.9 | 100 | 66.7 | 103 | 134 | 39.3 | 62.4 | 23.8 |
| RTL Random (Integer) |  | **6.06** | **70.8** | **4.61** | 3,578 | **57.4** | **2.76** | 2,933 | **15.0** |
| Mulberry32 | 2017 | 70.8 | 132 | 78.4 | 101 | 191 | 43.6 | 68.6 | 36.8 |
| Multiply-with-carry | 1994 | 80.3 | 145 | 85.8 | 108 | 196 | 45.6 | 68.6 | 29.6 |
| Lehmer (MINSTD 16807) | 1951 | 85.0 | 162 | 73.5 | 105 | 185 | 46.0 | 79.7 | 29.5 |
| KISS | 1993 | 91.6 | 111 | 91.5 | 136 | 176 | 50.7 | 73.4 | 30.0 |
| SplitMix | 2014 | 82.9 | 163 | 78.8 | 116 | 194 | 45.8 | 72.0 | 36.5 |
| Squares | 2020 | 85.8 | 167 | 72.2 | 107 | 209 | 46.9 | 69.8 | 37.9 |
| Xoroshiro128+ | 2018 | 87.6 | 207 | 87.7 | **99.1** | 218 | 49.2 | 74.0 | 38.3 |
| Middle-Square Weyl | 2017 | 78.8 | 201 | 96.3 | 103 | 245 | 44.6 | **66.7** | 43.7 |
| PCG32 | 2014 | 81.7 | 194 | 78.1 | 115 | 258 | 45.7 | 67.8 | 46.6 |
| xorshiftr+ | 2018 | 97.7 | 186 | 97.1 | 119 | 188 | 50.0 | 71.2 | 38.6 |
| Xorshift (xorshift32) | 2003 | 89.2 | 218 | 74.7 | 120 | 277 | 46.3 | 68.8 | 45.2 |
| RCB | 2016 | 118 | 146 | 105 | 119 | 208 | 51.4 | 78.3 | 45.3 |
| LXM (L64X128Mix) | 2021 | 91.3 | 227 | 85.3 | 111 | 251 | 46.4 | 77.1 | 48.1 |
| Collatz-Weyl (CWG64) | 2023 | 126 | 229 | 77.5 | 127 | 250 | 52.4 | 81.5 | 47.1 |
| Middle-square (8 digits) | 1946 | 249 | 329 | 86.2 | 115 | 200 | 47.2 | 75.0 | 34.8 |
| LFSR | 1965 | 138 | 140 | 113 | 154 | 183 | 71.1 | 121 | 53.8 |
| JSF | 2007 | 194 | 232 | 149 | 159 | 275 | 87.8 | 122 | 105 |
| LCG (ranqd1) | 1958 | 250 | 267 | 190 | 187 | 325 | 90.0 | 129 | 51.1 |
| ACORN (order 10) | 1989 | 283 | 488 | 144 | 213 | 482 | 125 | 142 | 82.5 |
| Add-with-carry | 1991 | 248 | 497 | 200 | 225 | 480 | 148 | 165 | 83.3 |
| Subtract-with-borrow | 1991 | 189 | 487 | 220 | 268 | 487 | 149 | 165 | 88.2 |
| MIXMAX (N=17) | 1991 | 523 | 719 | 230 | 304 | 584 | 146 | 201 | 125 |
| Lagged Fibonacci (55,24) | 1958 | 365 | 892 | 342 | 361 | 863 | 236 | 256 | 147 |
| Mersenne Twister (MT19937) | 1998 | 4,993 | 12,482 | 3,660 | 3,582 | 10,133 | 1,294 | 3,017 | 2,518 |
| ISAAC | 1996 | 5,650 | 11,958 | 4,354 | 3,569 | 10,988 | 1,942 | 2,716 | 2,946 |
| ISAAC-64 | 1996 | 9,496 | 14,999 | 4,468 | 3,391 | 13,184 | 1,972 | 2,781 | 3,307 |
| Blum Blum Shub (64-bit M) | 1986 | 18,403 | 15,883 | 7,543 | 7,798 | 10,217 | 8,437 | 5,877 | 8,266 |
| CMWC (4096) | 1997 | 15,043 | 45,649 | 18,330 | 15,823 | 33,148 | 11,296 | 11,867 | 7,222 |

The Delphi RTL row only assigns `RandSeed` and allocates nothing, so compare library rows against
*Baseline (counter)*, which pays the same object allocation they do.

</details>

## Adding a run

After adding the report, run `python3 make_tables.py` to rebuild the tables and `results.csv` (`--check` only verifies).


Build `prng_bench` in Release (Delphi) or with `-O3` (FPC), as described in
[`cli/README.md`](cli/README.md#building), and save the report next to these:

```sh
prng_bench --md-file samples/benchmark/<Platform><Compiler>.md
```

Use `--thorough` (9 samples of 250 ms) if the numbers are meant to settle a close comparison. Then
add the file to the table under [The reports](#the-reports) and a column to the side-by-side tables.
