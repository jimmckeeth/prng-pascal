# PRNG benchmark

- Free Pascal 3.2.2, x86_64-Win64 (64-bit), optimization unknown
- CPU: AMD Ryzen 5 3600 6-Core Processor (AuthenticAMD, family 23 model 113 stepping 0), 6 logical processors
- CPU features: x86-64 SSE2 SSE3 SSSE3 SSE4.1 SSE4.2 POPCNT AVX AVX2 FMA F16C BMI1 BMI2 ADX AES-NI PCLMUL SHA RDRAND RDSEED
- 5 samples x ~100 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2014 | SplitMix | Holon.PRNG | 2.32 | 9.7 | 430.8 | 1723.1 | 3.70x |  |
| 2 | 2018 | xorshiftr+ | Holon.PRNG | 2.56 | 10.2 | 391.2 | 1565.0 | 3.36x |  |
| 3 |  | Baseline (counter) | Baseline | 3.00 | 11.1 | 333.5 | 1333.8 | 2.87x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 4 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 3.34 | 16.8 | 299.4 | 1197.6 | 2.57x |  |
| 5 | 1958 | LCG (ranqd1) | Holon.PRNG | 3.35 | 5.4 | 298.8 | 1195.3 | 2.57x |  |
| 6 | 2020 | Squares | Holon.PRNG | 3.54 | 23.9 | 282.3 | 1129.3 | 2.43x |  |
| 7 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 3.58 | 19.7 | 279.1 | 1116.4 | 2.40x |  |
| 8 | 2017 | Mulberry32 | Holon.PRNG | 3.60 | 23.0 | 277.9 | 1111.7 | 2.39x |  |
| 9 | 1993 | KISS | Holon.PRNG | 3.76 | 13.9 | 265.8 | 1063.1 | 2.28x |  |
| 10 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 3.77 | 23.7 | 265.5 | 1062.1 | 2.28x | 31-bit output |
| 11 | 2014 | PCG32 | Holon.PRNG | 4.17 | 12.2 | 239.7 | 958.9 | 2.06x |  |
| 12 | 2007 | JSF | Holon.PRNG | 4.35 | 21.6 | 229.8 | 919.0 | 1.97x |  |
| 13 | 2018 | Xoroshiro128+ | Holon.PRNG | 4.52 | 17.1 | 221.5 | 885.8 | 1.90x |  |
| 14 | 1991 | Add-with-carry | Holon.PRNG | 4.63 | 22.5 | 216.0 | 863.8 | 1.86x |  |
| 15 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 4.81 | 22.8 | 208.1 | 832.4 | 1.79x |  |
| 16 | 1994 | Multiply-with-carry | Holon.PRNG | 5.02 | 19.4 | 199.4 | 797.5 | 1.71x |  |
| 17 | 2017 | Middle-Square Weyl | Holon.PRNG | 5.53 | 23.8 | 180.9 | 723.5 | 1.55x |  |
| 18 | 1991 | MIXMAX (N=17) | Holon.PRNG | 5.91 | 15.3 | 169.2 | 676.8 | 1.45x |  |
| 19 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 6.05 | 7.1 | 165.3 | 661.1 | 1.42x |  |
| 20 | 1997 | CMWC (4096) | Holon.PRNG | 6.23 | 5.2 | 160.5 | 641.9 | 1.38x |  |
| 21 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 6.57 | 21.3 | 152.1 | 608.5 | 1.31x |  |
| 22 |  | RTL Random (Float) | RTL | 7.29 | 24.8 | 137.2 | 548.8 | 1.18x | Extended/Double in [0, 1) |
| 23 |  | RTL Random (Integer) | RTL | 8.60 | 25.1 | 116.3 | 465.4 | 1.00x | FPC: MT19937 behind it; 31-bit range |
| 24 | 1996 | ISAAC | Holon.CSPRNG | 9.24 | 23.4 | 108.2 | 432.8 | 0.930x | cryptographic; refills 256 words at a time |
| 25 | 1991 | Subtract-with-borrow | Holon.PRNG | 12.13 | 17.7 | 82.45 | 329.8 | 0.709x |  |
| 26 | 1996 | ISAAC-64 | Holon.CSPRNG | 12.88 | 15.3 | 77.64 | 310.6 | 0.667x | cryptographic; refills 256 words at a time |
| 27 | 1989 | ACORN (order 10) | Holon.PRNG | 13.87 | 9.5 | 72.09 | 288.3 | 0.620x |  |
| 28 | 1946 | Middle-square (8 digits) | Holon.PRNG | 18.17 | 22.3 | 55.03 | 220.1 | 0.473x | output < 10^8, not full 32-bit |
| 29 | 2016 | RCB | Holon.PRNG | 38.60 | 24.4 | 25.90 | 103.6 | 0.223x |  |
| 30 | 1965 | LFSR | Holon.PRNG | 83.65 | 10.7 | 11.95 | 47.82 | 0.103x | bit generator: 32 steps per Next |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 7739.63 | 12.6 | 0.129 | 0.517 | 0.00111x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2018 | xorshiftr+ | Holon.PRNG | 1.68 | 24.4 | 595.9 | 4767.1 | 5.12x |  |
| 2 | 2014 | SplitMix | Holon.PRNG | 1.69 | 23.8 | 592.0 | 4735.7 | 5.09x |  |
| 3 | 2018 | Xoroshiro128+ | Holon.PRNG | 1.87 | 14.8 | 536.0 | 4287.9 | 4.61x |  |
| 4 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 3.03 | 3.7 | 329.6 | 2636.7 | 2.83x |  |
| 5 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 3.65 | 13.5 | 274.1 | 2193.1 | 2.36x |  |
| 6 | 1996 | ISAAC-64 | Holon.CSPRNG | 11.67 | 10.2 | 85.66 | 685.3 | 0.736x | cryptographic; refills 256 words at a time |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 95.12 | 28.4 | 10.51 | 55.96x |  |
| 2 | 2014 | SplitMix | Holon.PRNG | 97.63 | 16.9 | 10.24 | 54.52x |  |
| 3 | 2020 | Squares | Holon.PRNG | 105.10 | 17.3 | 9.51 | 50.64x |  |
| 4 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 112.73 | 10.7 | 8.87 | 47.21x | 31-bit output |
| 5 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 128.64 | 20.5 | 7.77 | 41.37x |  |
| 6 | 1993 | KISS | Holon.PRNG | 133.04 | 18.9 | 7.52 | 40.01x |  |
| 7 | 2017 | Middle-Square Weyl | Holon.PRNG | 138.98 | 24.1 | 7.20 | 38.30x |  |
| 8 | 2016 | RCB | Holon.PRNG | 143.05 | 22.6 | 6.99 | 37.20x |  |
| 9 | 2014 | PCG32 | Holon.PRNG | 145.33 | 18.6 | 6.88 | 36.62x |  |
| 10 |  | Baseline (counter) | Baseline | 149.81 | 20.1 | 6.68 | 35.53x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 11 | 1994 | Multiply-with-carry | Holon.PRNG | 151.39 | 17.9 | 6.61 | 35.16x |  |
| 12 | 2017 | Mulberry32 | Holon.PRNG | 153.13 | 8.1 | 6.53 | 34.76x |  |
| 13 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 158.14 | 17.5 | 6.32 | 33.66x |  |
| 14 | 2018 | xorshiftr+ | Holon.PRNG | 158.14 | 7.5 | 6.32 | 33.66x |  |
| 15 | 1958 | LCG (ranqd1) | Holon.PRNG | 165.57 | 16.8 | 6.04 | 32.15x |  |
| 16 | 2018 | Xoroshiro128+ | Holon.PRNG | 170.93 | 10.6 | 5.85 | 31.14x |  |
| 17 | 1946 | Middle-square (8 digits) | Holon.PRNG | 175.81 | 8.9 | 5.69 | 30.27x | output < 10^8, not full 32-bit |
| 18 | 1965 | LFSR | Holon.PRNG | 176.14 | 18.7 | 5.68 | 30.22x | bit generator: 32 steps per Next |
| 19 | 2007 | JSF | Holon.PRNG | 187.91 | 20.8 | 5.32 | 28.32x |  |
| 20 | 1991 | Add-with-carry | Holon.PRNG | 264.69 | 18.1 | 3.78 | 20.11x |  |
| 21 | 1989 | ACORN (order 10) | Holon.PRNG | 291.65 | 16.1 | 3.43 | 18.25x |  |
| 22 | 1991 | MIXMAX (N=17) | Holon.PRNG | 346.42 | 19.8 | 2.89 | 15.36x |  |
| 23 | 1991 | Subtract-with-borrow | Holon.PRNG | 352.87 | 17.8 | 2.83 | 15.08x |  |
| 24 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 487.02 | 16.8 | 2.05 | 10.93x |  |
| 25 | 1996 | ISAAC-64 | Holon.CSPRNG | 3417.48 | 12.3 | 0.293 | 1.56x | cryptographic; refills 256 words at a time |
| 26 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 3723.99 | 11.3 | 0.269 | 1.43x |  |
| 27 | 1996 | ISAAC | Holon.CSPRNG | 4052.78 | 19.1 | 0.247 | 1.31x | cryptographic; refills 256 words at a time |
| 28 |  | RTL Random (Integer) | RTL | 5322.22 | 9.6 | 0.188 | 1.00x | FPC: MT19937 behind it; 31-bit range |
| 29 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 10410.42 | 15.4 | 0.096 | 0.511x | bit generator; wide M takes the shift-add MulMod path |
| 30 | 1997 | CMWC (4096) | Holon.PRNG | 17848.73 | 23.2 | 0.056 | 0.298x |  |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
