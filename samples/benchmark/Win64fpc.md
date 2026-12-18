# PRNG benchmark

- Free Pascal 3.2.2, x86_64-Win64 (64-bit), optimization Level 3 (-O3)
- CPU: AMD Ryzen 5 3600 6-Core Processor (AuthenticAMD, family 23 model 113 stepping 0), 6 logical processors
- CPU features: x86-64 SSE2 SSE3 SSSE3 SSE4.1 SSE4.2 POPCNT AVX AVX2 FMA F16C BMI1 BMI2 ADX AES-NI PCLMUL SHA RDRAND RDSEED
- 9 samples x ~250 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 2.07 | 11.9 | 482.0 | 1928.0 | 3.35x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 | 2020 | Squares | Holon.PRNG | 2.66 | 13.2 | 375.5 | 1501.9 | 2.61x |  |
| 3 | 2014 | SplitMix | Holon.PRNG | 2.79 | 5.7 | 358.4 | 1433.7 | 2.49x |  |
| 4 | 2017 | Mulberry32 | Holon.PRNG | 2.89 | 9.7 | 346.1 | 1384.3 | 2.41x |  |
| 5 | 2018 | Xoroshiro128+ | Holon.PRNG | 3.21 | 20.3 | 311.7 | 1246.9 | 2.17x |  |
| 6 | 2018 | xorshiftr+ | Holon.PRNG | 3.39 | 14.8 | 295.4 | 1181.6 | 2.06x |  |
| 7 | 2007 | JSF | Holon.PRNG | 3.44 | 8.6 | 290.5 | 1162.0 | 2.02x |  |
| 8 | 2014 | PCG32 | Holon.PRNG | 3.46 | 10.9 | 289.3 | 1157.2 | 2.01x |  |
| 9 | 2017 | Middle-Square Weyl | Holon.PRNG | 3.48 | 14.9 | 287.7 | 1150.9 | 2.00x |  |
| 10 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 3.50 | 11.0 | 285.9 | 1143.4 | 1.99x |  |
| 11 | 1958 | LCG (ranqd1) | Holon.PRNG | 3.65 | 6.5 | 274.0 | 1096.0 | 1.91x |  |
| 12 | 1991 | Add-with-carry | Holon.PRNG | 3.73 | 15.4 | 268.4 | 1073.7 | 1.87x |  |
| 13 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 3.82 | 11.1 | 261.4 | 1045.8 | 1.82x |  |
| 14 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 3.86 | 11.5 | 259.2 | 1037.0 | 1.80x | 31-bit output |
| 15 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 3.96 | 18.2 | 252.3 | 1009.2 | 1.76x |  |
| 16 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 4.14 | 4.4 | 241.4 | 965.4 | 1.68x |  |
| 17 | 1993 | KISS | Holon.PRNG | 4.36 | 7.0 | 229.5 | 917.8 | 1.60x |  |
| 18 | 1994 | Multiply-with-carry | Holon.PRNG | 4.45 | 17.1 | 224.6 | 898.5 | 1.56x |  |
| 19 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 4.56 | 12.3 | 219.2 | 876.6 | 1.53x |  |
| 20 | 1997 | CMWC (4096) | Holon.PRNG | 4.57 | 13.8 | 218.9 | 875.6 | 1.52x |  |
| 21 | 1991 | MIXMAX (N=17) | Holon.PRNG | 5.52 | 13.9 | 181.3 | 725.3 | 1.26x |  |
| 22 |  | RTL Random (Float) | RTL | 6.79 | 9.7 | 147.3 | 589.4 | 1.03x | Extended/Double in [0, 1) |
| 23 |  | RTL Random (Integer) | RTL | 6.96 | 12.9 | 143.7 | 574.7 | 1.00x | FPC: MT19937 behind it; 31-bit range |
| 24 | 1996 | ISAAC | Holon.CSPRNG | 7.77 | 15.6 | 128.6 | 514.5 | 0.895x | cryptographic; refills 256 words at a time |
| 25 | 1996 | ISAAC-64 | Holon.CSPRNG | 9.09 | 6.9 | 110.1 | 440.2 | 0.766x | cryptographic; refills 256 words at a time |
| 26 | 1991 | Subtract-with-borrow | Holon.PRNG | 10.18 | 8.4 | 98.27 | 393.1 | 0.684x |  |
| 27 | 1989 | ACORN (order 10) | Holon.PRNG | 13.90 | 12.1 | 71.93 | 287.7 | 0.501x |  |
| 28 | 1946 | Middle-square (8 digits) | Holon.PRNG | 17.39 | 16.9 | 57.49 | 230.0 | 0.400x | output < 10^8, not full 32-bit |
| 29 | 2016 | RCB | Holon.PRNG | 31.61 | 16.8 | 31.64 | 126.5 | 0.220x |  |
| 30 | 1965 | LFSR | Holon.PRNG | 66.66 | 14.5 | 15.00 | 60.01 | 0.104x | bit generator: 32 steps per Next |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 7880.53 | 16.5 | 0.127 | 0.508 | 0.00088x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2018 | xorshiftr+ | Holon.PRNG | 1.34 | 14.0 | 745.5 | 5964.1 | 5.19x |  |
| 2 | 2014 | SplitMix | Holon.PRNG | 1.41 | 10.1 | 707.5 | 5660.2 | 4.92x |  |
| 3 | 2018 | Xoroshiro128+ | Holon.PRNG | 1.80 | 25.9 | 555.6 | 4444.7 | 3.87x |  |
| 4 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 2.12 | 12.2 | 470.9 | 3767.5 | 3.28x |  |
| 5 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 4.16 | 11.1 | 240.5 | 1924.2 | 1.67x |  |
| 6 | 1996 | ISAAC-64 | Holon.CSPRNG | 8.65 | 14.7 | 115.6 | 924.4 | 0.804x | cryptographic; refills 256 words at a time |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 | 2018 | Xoroshiro128+ | Holon.PRNG | 99.13 | 10.0 | 10.09 | 36.10x |  |
| 2 | 2017 | Mulberry32 | Holon.PRNG | 100.67 | 10.3 | 9.93 | 35.54x |  |
| 3 | 2017 | Middle-Square Weyl | Holon.PRNG | 103.01 | 11.4 | 9.71 | 34.74x |  |
| 4 |  | Baseline (counter) | Baseline | 103.08 | 16.1 | 9.70 | 34.71x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 5 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 105.43 | 14.0 | 9.49 | 33.94x | 31-bit output |
| 6 | 2020 | Squares | Holon.PRNG | 107.33 | 11.9 | 9.32 | 33.34x |  |
| 7 | 1994 | Multiply-with-carry | Holon.PRNG | 108.21 | 10.5 | 9.24 | 33.07x |  |
| 8 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 111.34 | 10.8 | 8.98 | 32.14x |  |
| 9 | 2014 | PCG32 | Holon.PRNG | 114.63 | 14.7 | 8.72 | 31.22x |  |
| 10 | 1946 | Middle-square (8 digits) | Holon.PRNG | 115.29 | 18.0 | 8.67 | 31.04x | output < 10^8, not full 32-bit |
| 11 | 2014 | SplitMix | Holon.PRNG | 115.52 | 11.8 | 8.66 | 30.98x |  |
| 12 | 2016 | RCB | Holon.PRNG | 119.29 | 6.9 | 8.38 | 30.00x |  |
| 13 | 2018 | xorshiftr+ | Holon.PRNG | 119.30 | 16.6 | 8.38 | 29.99x |  |
| 14 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 119.75 | 11.8 | 8.35 | 29.88x |  |
| 15 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 126.61 | 19.9 | 7.90 | 28.26x |  |
| 16 | 1993 | KISS | Holon.PRNG | 135.86 | 14.7 | 7.36 | 26.34x |  |
| 17 | 1965 | LFSR | Holon.PRNG | 154.35 | 14.8 | 6.48 | 23.18x | bit generator: 32 steps per Next |
| 18 | 2007 | JSF | Holon.PRNG | 159.05 | 9.7 | 6.29 | 22.50x |  |
| 19 | 1958 | LCG (ranqd1) | Holon.PRNG | 187.28 | 14.6 | 5.34 | 19.11x |  |
| 20 | 1989 | ACORN (order 10) | Holon.PRNG | 212.83 | 8.6 | 4.70 | 16.81x |  |
| 21 | 1991 | Add-with-carry | Holon.PRNG | 225.11 | 17.2 | 4.44 | 15.90x |  |
| 22 | 1991 | Subtract-with-borrow | Holon.PRNG | 268.47 | 12.5 | 3.72 | 13.33x |  |
| 23 | 1991 | MIXMAX (N=17) | Holon.PRNG | 303.59 | 11.4 | 3.29 | 11.79x |  |
| 24 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 360.98 | 10.2 | 2.77 | 9.91x |  |
| 25 | 1996 | ISAAC-64 | Holon.CSPRNG | 3390.65 | 13.2 | 0.295 | 1.06x | cryptographic; refills 256 words at a time |
| 26 | 1996 | ISAAC | Holon.CSPRNG | 3568.90 | 10.6 | 0.280 | 1.00x | cryptographic; refills 256 words at a time |
| 27 |  | RTL Random (Integer) | RTL | 3578.33 | 10.6 | 0.279 | 1.00x | FPC: MT19937 behind it; 31-bit range |
| 28 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 3582.16 | 8.6 | 0.279 | 0.999x |  |
| 29 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 7798.00 | 10.0 | 0.128 | 0.459x | bit generator; wide M takes the shift-add MulMod path |
| 30 | 1997 | CMWC (4096) | Holon.PRNG | 15822.56 | 15.3 | 0.063 | 0.226x |  |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
