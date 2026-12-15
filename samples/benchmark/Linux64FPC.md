# PRNG benchmark

- Free Pascal 3.2.2, x86_64-Linux (64-bit), optimization level 3 (-O3)
- CPU: AMD Ryzen 5 3600 6-Core Processor (AuthenticAMD, family 23 model 113 stepping 0), 1 logical processors
- CPU features: x86-64 SSE2 SSE3 SSSE3 SSE4.1 SSE4.2 POPCNT AVX AVX2 FMA F16C BMI1 BMI2 ADX AES-NI PCLMUL SHA RDRAND RDSEED
- 5 samples x ~100 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 1.73 | 3.3 | 579.3 | 2317.2 | 2.91x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 | 2014 | SplitMix | Holon.PRNG | 2.14 | 1.2 | 468.1 | 1872.5 | 2.35x |  |
| 3 | 2020 | Squares | Holon.PRNG | 2.29 | 1.0 | 436.9 | 1747.7 | 2.20x |  |
| 4 | 2017 | Mulberry32 | Holon.PRNG | 2.31 | 2.4 | 433.5 | 1733.9 | 2.18x |  |
| 5 | 2018 | xorshiftr+ | Holon.PRNG | 2.55 | 2.6 | 392.4 | 1569.6 | 1.97x |  |
| 6 | 2007 | JSF | Holon.PRNG | 2.75 | 0.8 | 363.1 | 1452.5 | 1.83x |  |
| 7 | 2014 | PCG32 | Holon.PRNG | 2.80 | 0.8 | 357.1 | 1428.2 | 1.79x |  |
| 8 | 2018 | Xoroshiro128+ | Holon.PRNG | 2.88 | 1.3 | 346.7 | 1386.8 | 1.74x |  |
| 9 | 2017 | Middle-Square Weyl | Holon.PRNG | 3.02 | 0.3 | 331.0 | 1323.8 | 1.66x |  |
| 10 | 1958 | LCG (ranqd1) | Holon.PRNG | 3.03 | 0.9 | 329.6 | 1318.6 | 1.66x |  |
| 11 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 3.05 | 0.7 | 327.8 | 1311.2 | 1.65x |  |
| 12 | 1991 | Add-with-carry | Holon.PRNG | 3.07 | 1.2 | 325.5 | 1301.9 | 1.64x |  |
| 13 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 3.09 | 0.4 | 324.1 | 1296.5 | 1.63x | 31-bit output |
| 14 | 1994 | Multiply-with-carry | Holon.PRNG | 3.18 | 0.8 | 314.5 | 1258.1 | 1.58x |  |
| 15 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 3.27 | 1.2 | 305.8 | 1223.2 | 1.54x |  |
| 16 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 3.30 | 2.3 | 303.3 | 1213.4 | 1.52x |  |
| 17 | 1997 | CMWC (4096) | Holon.PRNG | 3.42 | 0.4 | 292.4 | 1169.6 | 1.47x |  |
| 18 | 1993 | KISS | Holon.PRNG | 3.45 | 0.8 | 289.7 | 1158.8 | 1.46x |  |
| 19 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 3.63 | 7.8 | 275.2 | 1100.8 | 1.38x |  |
| 20 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 3.81 | 1.4 | 262.4 | 1049.6 | 1.32x |  |
| 21 |  | RTL Random (Integer) | RTL | 5.03 | 0.9 | 198.9 | 795.8 | 1.00x | FPC: MT19937 behind it; 31-bit range |
| 22 | 1991 | MIXMAX (N=17) | Holon.PRNG | 5.44 | 0.8 | 183.8 | 735.3 | 0.924x |  |
| 23 | 1996 | ISAAC | Holon.CSPRNG | 6.32 | 0.5 | 158.3 | 633.2 | 0.796x | cryptographic; refills 256 words at a time |
| 24 | 1996 | ISAAC-64 | Holon.CSPRNG | 7.15 | 0.7 | 139.8 | 559.3 | 0.703x | cryptographic; refills 256 words at a time |
| 25 | 1991 | Subtract-with-borrow | Holon.PRNG | 7.88 | 0.8 | 126.9 | 507.6 | 0.638x |  |
| 26 | 1989 | ACORN (order 10) | Holon.PRNG | 9.42 | 0.6 | 106.2 | 424.7 | 0.534x |  |
| 27 | 1946 | Middle-square (8 digits) | Holon.PRNG | 14.02 | 0.3 | 71.32 | 285.3 | 0.358x | output < 10^8, not full 32-bit |
| 28 |  | RTL Random (Float) | RTL | 18.05 | 0.6 | 55.39 | 221.6 | 0.278x | Extended/Double in [0, 1) |
| 29 | 2016 | RCB | Holon.PRNG | 24.77 | 1.0 | 40.37 | 161.5 | 0.203x |  |
| 30 | 1965 | LFSR | Holon.PRNG | 48.10 | 0.5 | 20.79 | 83.17 | 0.105x | bit generator: 32 steps per Next |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 6019.80 | 0.2 | 0.166 | 0.664 | 0.00083x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2014 | SplitMix | Holon.PRNG | 1.22 | 1.3 | 820.5 | 6564.1 | 4.12x |  |
| 2 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 2.14 | 0.4 | 467.4 | 3738.9 | 2.35x |  |
| 3 | 2018 | xorshiftr+ | Holon.PRNG | 2.31 | 2.4 | 433.0 | 3463.7 | 2.18x |  |
| 4 | 2018 | Xoroshiro128+ | Holon.PRNG | 2.59 | 15.4 | 385.8 | 3086.8 | 1.94x |  |
| 5 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 3.21 | 0.5 | 311.2 | 2489.6 | 1.56x |  |
| 6 | 1996 | ISAAC-64 | Holon.CSPRNG | 6.38 | 1.1 | 156.8 | 1254.0 | 0.788x | cryptographic; refills 256 words at a time |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 62.36 | 1.3 | 16.03 | 47.04x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 | 2017 | Middle-Square Weyl | Holon.PRNG | 66.65 | 0.5 | 15.00 | 44.02x |  |
| 3 | 2014 | PCG32 | Holon.PRNG | 67.80 | 0.7 | 14.75 | 43.27x |  |
| 4 | 2017 | Mulberry32 | Holon.PRNG | 68.57 | 2.6 | 14.58 | 42.78x |  |
| 5 | 1994 | Multiply-with-carry | Holon.PRNG | 68.60 | 1.8 | 14.58 | 42.76x |  |
| 6 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 68.75 | 1.1 | 14.54 | 42.67x |  |
| 7 | 2020 | Squares | Holon.PRNG | 69.75 | 1.0 | 14.34 | 42.05x |  |
| 8 | 2018 | xorshiftr+ | Holon.PRNG | 71.25 | 1.0 | 14.04 | 41.17x |  |
| 9 | 2014 | SplitMix | Holon.PRNG | 71.95 | 1.2 | 13.90 | 40.77x |  |
| 10 | 1993 | KISS | Holon.PRNG | 73.36 | 0.6 | 13.63 | 39.99x |  |
| 11 | 2018 | Xoroshiro128+ | Holon.PRNG | 73.97 | 2.9 | 13.52 | 39.66x |  |
| 12 | 1946 | Middle-square (8 digits) | Holon.PRNG | 75.05 | 0.7 | 13.32 | 39.09x | output < 10^8, not full 32-bit |
| 13 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 77.13 | 3.5 | 12.96 | 38.03x |  |
| 14 | 2016 | RCB | Holon.PRNG | 78.34 | 2.1 | 12.76 | 37.44x |  |
| 15 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 79.66 | 1.4 | 12.55 | 36.82x | 31-bit output |
| 16 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 81.48 | 1.3 | 12.27 | 36.00x |  |
| 17 | 1965 | LFSR | Holon.PRNG | 120.67 | 0.7 | 8.29 | 24.31x | bit generator: 32 steps per Next |
| 18 | 2007 | JSF | Holon.PRNG | 122.46 | 1.3 | 8.17 | 23.95x |  |
| 19 | 1958 | LCG (ranqd1) | Holon.PRNG | 129.01 | 2.8 | 7.75 | 22.74x |  |
| 20 | 1989 | ACORN (order 10) | Holon.PRNG | 141.88 | 1.2 | 7.05 | 20.68x |  |
| 21 | 1991 | Subtract-with-borrow | Holon.PRNG | 164.99 | 1.2 | 6.06 | 17.78x |  |
| 22 | 1991 | Add-with-carry | Holon.PRNG | 165.39 | 1.4 | 6.05 | 17.74x |  |
| 23 | 1991 | MIXMAX (N=17) | Holon.PRNG | 200.83 | 0.9 | 4.98 | 14.61x |  |
| 24 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 256.11 | 0.7 | 3.90 | 11.45x |  |
| 25 | 1996 | ISAAC | Holon.CSPRNG | 2716.46 | 1.3 | 0.368 | 1.08x | cryptographic; refills 256 words at a time |
| 26 | 1996 | ISAAC-64 | Holon.CSPRNG | 2780.82 | 1.0 | 0.360 | 1.05x | cryptographic; refills 256 words at a time |
| 27 |  | RTL Random (Integer) | RTL | 2933.43 | 0.4 | 0.341 | 1.00x | FPC: MT19937 behind it; 31-bit range |
| 28 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 3016.73 | 0.8 | 0.331 | 0.972x |  |
| 29 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 5876.77 | 0.2 | 0.170 | 0.499x | bit generator; wide M takes the shift-add MulMod path |
| 30 | 1997 | CMWC (4096) | Holon.PRNG | 11867.01 | 0.9 | 0.084 | 0.247x |  |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
