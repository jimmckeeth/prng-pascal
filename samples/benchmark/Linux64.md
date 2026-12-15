# PRNG benchmark

- Delphi (CompilerVersion 37.0), x86_64-linux (64-bit), optimization on
- Linux Mint 22.3 #155-Ubuntu SMP PREEMPT_DYNAMIC Wed Dec  2 12:32:28 UTC 2026 (Version 6.8.0)
- CPU: AMD Ryzen 5 3600 6-Core Processor (AuthenticAMD, family 23 model 113 stepping 0), 12 logical processors
- CPU features: x86-64 SSE2 SSE3 SSSE3 SSE4.1 SSE4.2 POPCNT AVX AVX2 FMA F16C BMI1 BMI2 ADX AES-NI PCLMUL SHA RDRAND RDSEED
- 5 samples x ~100 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 1.99 | 0.5 | 503.6 | 2014.4 | 1.40x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 | 2014 | SplitMix | Holon.PRNG | 2.13 | 5.5 | 470.1 | 1880.2 | 1.30x |  |
| 3 | 2017 | Mulberry32 | Holon.PRNG | 2.21 | 0.5 | 451.9 | 1807.5 | 1.25x |  |
| 4 | 2018 | xorshiftr+ | Holon.PRNG | 2.55 | 0.3 | 391.8 | 1567.3 | 1.09x |  |
| 5 | 2020 | Squares | Holon.PRNG | 2.56 | 0.2 | 391.4 | 1565.5 | 1.09x |  |
| 6 | 2014 | PCG32 | Holon.PRNG | 2.72 | 0.4 | 368.2 | 1472.6 | 1.02x |  |
| 7 | 2007 | JSF | Holon.PRNG | 2.72 | 0.9 | 367.2 | 1468.7 | 1.02x |  |
| 8 | 2018 | Xoroshiro128+ | Holon.PRNG | 2.76 | 0.3 | 362.3 | 1449.0 | 1.00x |  |
| 9 |  | RTL Random (Integer) | RTL | 2.77 | 1.2 | 360.6 | 1442.4 | 1.00x | Delphi: 32-bit LCG behind it; 31-bit range |
| 10 | 1994 | Multiply-with-carry | Holon.PRNG | 2.81 | 0.4 | 356.1 | 1424.4 | 0.988x |  |
| 11 | 1997 | CMWC (4096) | Holon.PRNG | 2.86 | 0.2 | 350.0 | 1399.8 | 0.971x |  |
| 12 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 2.91 | 0.9 | 343.8 | 1375.4 | 0.954x |  |
| 13 | 1991 | Add-with-carry | Holon.PRNG | 2.93 | 0.3 | 341.2 | 1364.8 | 0.946x |  |
| 14 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 2.95 | 0.8 | 339.3 | 1357.3 | 0.941x |  |
| 15 | 2017 | Middle-Square Weyl | Holon.PRNG | 2.96 | 0.3 | 338.1 | 1352.6 | 0.938x |  |
| 16 | 1958 | LCG (ranqd1) | Holon.PRNG | 3.00 | 0.4 | 333.2 | 1332.9 | 0.924x |  |
| 17 | 1991 | Subtract-with-borrow | Holon.PRNG | 3.10 | 0.2 | 323.0 | 1292.1 | 0.896x |  |
| 18 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 3.21 | 0.4 | 311.7 | 1246.7 | 0.864x |  |
| 19 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 3.24 | 0.2 | 308.6 | 1234.2 | 0.856x |  |
| 20 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 3.26 | 0.3 | 306.3 | 1225.1 | 0.849x |  |
| 21 | 1993 | KISS | Holon.PRNG | 3.39 | 3.6 | 295.0 | 1180.0 | 0.818x |  |
| 22 | 1991 | MIXMAX (N=17) | Holon.PRNG | 3.51 | 0.3 | 285.1 | 1140.4 | 0.791x |  |
| 23 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 3.64 | 0.1 | 275.1 | 1100.4 | 0.763x | 31-bit output |
| 24 | 1989 | ACORN (order 10) | Holon.PRNG | 5.61 | 1.5 | 178.2 | 712.7 | 0.494x |  |
| 25 | 1996 | ISAAC | Holon.CSPRNG | 6.12 | 0.2 | 163.4 | 653.8 | 0.453x | cryptographic; refills 256 words at a time |
| 26 |  | RTL Random (Float) | RTL | 6.12 | 0.6 | 163.4 | 653.6 | 0.453x | Extended/Double in [0, 1) |
| 27 | 1996 | ISAAC-64 | Holon.CSPRNG | 6.17 | 0.8 | 162.2 | 648.6 | 0.450x | cryptographic; refills 256 words at a time |
| 28 | 1946 | Middle-square (8 digits) | Holon.PRNG | 14.44 | 0.4 | 69.27 | 277.1 | 0.192x | output < 10^8, not full 32-bit |
| 29 | 2016 | RCB | Holon.PRNG | 16.27 | 1.8 | 61.48 | 245.9 | 0.170x |  |
| 30 | 1965 | LFSR | Holon.PRNG | 35.36 | 0.2 | 28.28 | 113.1 | 0.078x | bit generator: 32 steps per Next |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 9033.33 | 0.6 | 0.111 | 0.443 | 0.00031x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2018 | xorshiftr+ | Holon.PRNG | 0.88 | 0.3 | 1138.9 | 9111.2 | 3.16x |  |
| 2 | 2018 | Xoroshiro128+ | Holon.PRNG | 1.08 | 0.4 | 925.7 | 7406.0 | 2.57x |  |
| 3 | 2014 | SplitMix | Holon.PRNG | 1.16 | 3.6 | 863.2 | 6905.9 | 2.39x |  |
| 4 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 1.56 | 0.3 | 641.6 | 5132.5 | 1.78x |  |
| 5 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 3.13 | 0.3 | 319.8 | 2558.3 | 0.887x |  |
| 6 | 1996 | ISAAC-64 | Holon.CSPRNG | 6.18 | 0.5 | 161.8 | 1294.8 | 0.449x | cryptographic; refills 256 words at a time |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 |  | RTL Random (Integer) | RTL | 2.76 | 1.6 | 362.4 | 1.00x | Delphi: 32-bit LCG behind it; 31-bit range |
| 2 |  | Baseline (counter) | Baseline | 39.29 | 1.7 | 25.45 | 0.070x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 3 | 2017 | Mulberry32 | Holon.PRNG | 43.62 | 1.0 | 22.93 | 0.063x |  |
| 4 | 2017 | Middle-Square Weyl | Holon.PRNG | 44.58 | 0.7 | 22.43 | 0.062x |  |
| 5 | 1994 | Multiply-with-carry | Holon.PRNG | 45.59 | 0.6 | 21.94 | 0.061x |  |
| 6 | 2014 | PCG32 | Holon.PRNG | 45.74 | 1.3 | 21.86 | 0.060x |  |
| 7 | 2014 | SplitMix | Holon.PRNG | 45.83 | 0.7 | 21.82 | 0.060x |  |
| 8 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 46.00 | 1.3 | 21.74 | 0.060x | 31-bit output |
| 9 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 46.26 | 1.2 | 21.62 | 0.060x |  |
| 10 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 46.41 | 0.8 | 21.55 | 0.059x |  |
| 11 | 2020 | Squares | Holon.PRNG | 46.89 | 1.5 | 21.33 | 0.059x |  |
| 12 | 1946 | Middle-square (8 digits) | Holon.PRNG | 47.18 | 1.4 | 21.19 | 0.058x | output < 10^8, not full 32-bit |
| 13 | 2018 | Xoroshiro128+ | Holon.PRNG | 49.25 | 0.5 | 20.31 | 0.056x |  |
| 14 | 2018 | xorshiftr+ | Holon.PRNG | 49.98 | 1.1 | 20.01 | 0.055x |  |
| 15 | 1993 | KISS | Holon.PRNG | 50.66 | 2.7 | 19.74 | 0.054x |  |
| 16 | 2016 | RCB | Holon.PRNG | 51.38 | 0.8 | 19.46 | 0.054x |  |
| 17 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 52.41 | 0.4 | 19.08 | 0.053x |  |
| 18 | 1965 | LFSR | Holon.PRNG | 71.11 | 0.5 | 14.06 | 0.039x | bit generator: 32 steps per Next |
| 19 | 2007 | JSF | Holon.PRNG | 87.82 | 1.6 | 11.39 | 0.031x |  |
| 20 | 1958 | LCG (ranqd1) | Holon.PRNG | 89.99 | 0.5 | 11.11 | 0.031x |  |
| 21 | 1989 | ACORN (order 10) | Holon.PRNG | 124.98 | 0.7 | 8.00 | 0.022x |  |
| 22 | 1991 | MIXMAX (N=17) | Holon.PRNG | 145.82 | 0.6 | 6.86 | 0.019x |  |
| 23 | 1991 | Add-with-carry | Holon.PRNG | 148.47 | 0.9 | 6.74 | 0.019x |  |
| 24 | 1991 | Subtract-with-borrow | Holon.PRNG | 149.15 | 0.5 | 6.70 | 0.019x |  |
| 25 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 235.53 | 1.0 | 4.25 | 0.012x |  |
| 26 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 1294.36 | 0.5 | 0.773 | 0.00213x |  |
| 27 | 1996 | ISAAC | Holon.CSPRNG | 1942.12 | 0.4 | 0.515 | 0.00142x | cryptographic; refills 256 words at a time |
| 28 | 1996 | ISAAC-64 | Holon.CSPRNG | 1972.32 | 0.9 | 0.507 | 0.00140x | cryptographic; refills 256 words at a time |
| 29 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 8437.06 | 0.8 | 0.119 | 0.00033x | bit generator; wide M takes the shift-add MulMod path |
| 30 | 1997 | CMWC (4096) | Holon.PRNG | 11296.47 | 0.6 | 0.089 | 0.00024x |  |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
