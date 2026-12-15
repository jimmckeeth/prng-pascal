# PRNG benchmark

- Delphi (CompilerVersion 37.0), i386-windows (32-bit), optimization on
- Windows 11 (Version 25H2, OS Build 26200.10251, 64-bit Edition)
- CPU: AMD Ryzen 5 3600 6-Core Processor (AuthenticAMD, family 23 model 113 stepping 0), 6 logical processors
- CPU features: x86-64 SSE2 SSE3 SSSE3 SSE4.1 SSE4.2 POPCNT AVX AVX2 FMA F16C BMI1 BMI2 ADX AES-NI PCLMUL SHA RDRAND RDSEED
- 5 samples x ~100 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 2.32 | 32.6 | 430.3 | 1721.1 | 1.23x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 |  | RTL Random (Integer) | RTL | 2.86 | 14.4 | 349.3 | 1397.1 | 1.00x | Delphi: 32-bit LCG behind it; 31-bit range |
| 3 | 2017 | Mulberry32 | Holon.PRNG | 2.96 | 24.6 | 338.3 | 1353.1 | 0.969x |  |
| 4 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 4.39 | 15.1 | 227.6 | 910.4 | 0.652x |  |
| 5 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 4.72 | 11.8 | 211.8 | 847.2 | 0.606x |  |
| 6 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 5.33 | 16.1 | 187.7 | 750.8 | 0.537x |  |
| 7 | 1991 | Add-with-carry | Holon.PRNG | 5.67 | 11.5 | 176.5 | 705.8 | 0.505x |  |
| 8 | 2018 | xorshiftr+ | Holon.PRNG | 6.00 | 17.9 | 166.6 | 666.4 | 0.477x |  |
| 9 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 6.01 | 23.3 | 166.3 | 665.1 | 0.476x | 31-bit output |
| 10 | 1993 | KISS | Holon.PRNG | 6.04 | 20.6 | 165.5 | 661.9 | 0.474x |  |
| 11 | 2007 | JSF | Holon.PRNG | 6.20 | 10.7 | 161.2 | 644.8 | 0.462x |  |
| 12 | 1994 | Multiply-with-carry | Holon.PRNG | 6.68 | 18.9 | 149.7 | 598.9 | 0.429x |  |
| 13 | 1997 | CMWC (4096) | Holon.PRNG | 6.90 | 26.1 | 144.9 | 579.8 | 0.415x |  |
| 14 | 1958 | LCG (ranqd1) | Holon.PRNG | 8.94 | 25.3 | 111.9 | 447.6 | 0.320x |  |
| 15 | 1996 | ISAAC | Holon.CSPRNG | 9.09 | 17.0 | 110.1 | 440.3 | 0.315x | cryptographic; refills 256 words at a time |
| 16 | 2014 | SplitMix | Holon.PRNG | 9.33 | 31.2 | 107.2 | 428.6 | 0.307x |  |
| 17 | 2018 | Xoroshiro128+ | Holon.PRNG | 9.88 | 11.6 | 101.2 | 404.9 | 0.290x |  |
| 18 | 2014 | PCG32 | Holon.PRNG | 9.88 | 7.0 | 101.2 | 404.8 | 0.290x |  |
| 19 | 2017 | Middle-Square Weyl | Holon.PRNG | 10.10 | 12.8 | 99.00 | 396.0 | 0.283x |  |
| 20 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 11.04 | 24.8 | 90.62 | 362.5 | 0.259x |  |
| 21 | 1996 | ISAAC-64 | Holon.CSPRNG | 11.94 | 17.9 | 83.78 | 335.1 | 0.240x | cryptographic; refills 256 words at a time |
| 22 | 1991 | MIXMAX (N=17) | Holon.PRNG | 12.84 | 21.2 | 77.86 | 311.5 | 0.223x |  |
| 23 |  | RTL Random (Float) | RTL | 13.25 | 17.7 | 75.46 | 301.8 | 0.216x | Extended/Double in [0, 1) |
| 24 | 1991 | Subtract-with-borrow | Holon.PRNG | 16.17 | 9.0 | 61.82 | 247.3 | 0.177x |  |
| 25 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 16.19 | 14.5 | 61.76 | 247.0 | 0.177x |  |
| 26 | 1989 | ACORN (order 10) | Holon.PRNG | 21.05 | 22.3 | 47.50 | 190.0 | 0.136x |  |
| 27 | 2020 | Squares | Holon.PRNG | 28.87 | 29.0 | 34.64 | 138.6 | 0.099x |  |
| 28 | 2016 | RCB | Holon.PRNG | 37.56 | 20.1 | 26.63 | 106.5 | 0.076x |  |
| 29 | 1965 | LFSR | Holon.PRNG | 44.72 | 20.2 | 22.36 | 89.44 | 0.064x | bit generator: 32 steps per Next |
| 30 | 1946 | Middle-square (8 digits) | Holon.PRNG | 199.87 | 27.2 | 5.00 | 20.01 | 0.014x | output < 10^8, not full 32-bit |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 17141.35 | 18.9 | 0.058 | 0.233 | 0.00017x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2018 | xorshiftr+ | Holon.PRNG | 8.06 | 24.4 | 124.1 | 992.6 | 0.355x |  |
| 2 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 9.56 | 7.8 | 104.6 | 836.7 | 0.299x |  |
| 3 | 2014 | SplitMix | Holon.PRNG | 9.70 | 10.7 | 103.1 | 824.6 | 0.295x |  |
| 4 | 2018 | Xoroshiro128+ | Holon.PRNG | 10.07 | 13.0 | 99.35 | 794.8 | 0.284x |  |
| 5 | 1996 | ISAAC-64 | Holon.CSPRNG | 16.23 | 21.8 | 61.60 | 492.8 | 0.176x | cryptographic; refills 256 words at a time |
| 6 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 17.52 | 33.6 | 57.06 | 456.5 | 0.163x |  |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 |  | RTL Random (Integer) | RTL | 3.99 | 11.3 | 250.4 | 1.00x | Delphi: 32-bit LCG behind it; 31-bit range |
| 2 | 2017 | Mulberry32 | Holon.PRNG | 52.81 | 13.5 | 18.94 | 0.076x |  |
| 3 |  | Baseline (counter) | Baseline | 60.03 | 30.7 | 16.66 | 0.067x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 4 | 2014 | SplitMix | Holon.PRNG | 72.71 | 22.4 | 13.75 | 0.055x |  |
| 5 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 78.80 | 23.7 | 12.69 | 0.051x |  |
| 6 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 83.95 | 28.5 | 11.91 | 0.048x | 31-bit output |
| 7 | 2018 | Xoroshiro128+ | Holon.PRNG | 85.43 | 15.9 | 11.70 | 0.047x |  |
| 8 | 2017 | Middle-Square Weyl | Holon.PRNG | 86.83 | 15.1 | 11.52 | 0.046x |  |
| 9 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 94.55 | 33.1 | 10.58 | 0.042x |  |
| 10 | 2020 | Squares | Holon.PRNG | 96.64 | 12.9 | 10.35 | 0.041x |  |
| 11 | 2016 | RCB | Holon.PRNG | 97.50 | 18.0 | 10.26 | 0.041x |  |
| 12 | 2014 | PCG32 | Holon.PRNG | 97.51 | 21.6 | 10.26 | 0.041x |  |
| 13 | 1994 | Multiply-with-carry | Holon.PRNG | 102.02 | 22.6 | 9.80 | 0.039x |  |
| 14 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 102.03 | 32.1 | 9.80 | 0.039x |  |
| 15 | 1993 | KISS | Holon.PRNG | 105.43 | 21.1 | 9.49 | 0.038x |  |
| 16 | 2018 | xorshiftr+ | Holon.PRNG | 109.69 | 25.1 | 9.12 | 0.036x |  |
| 17 | 1965 | LFSR | Holon.PRNG | 137.52 | 18.7 | 7.27 | 0.029x | bit generator: 32 steps per Next |
| 18 | 2007 | JSF | Holon.PRNG | 138.24 | 15.9 | 7.23 | 0.029x |  |
| 19 | 1946 | Middle-square (8 digits) | Holon.PRNG | 180.30 | 14.6 | 5.55 | 0.022x | output < 10^8, not full 32-bit |
| 20 | 1991 | Add-with-carry | Holon.PRNG | 190.58 | 22.4 | 5.25 | 0.021x |  |
| 21 | 1991 | Subtract-with-borrow | Holon.PRNG | 225.46 | 17.1 | 4.44 | 0.018x |  |
| 22 | 1958 | LCG (ranqd1) | Holon.PRNG | 233.15 | 28.4 | 4.29 | 0.017x |  |
| 23 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 310.51 | 25.7 | 3.22 | 0.013x |  |
| 24 | 1989 | ACORN (order 10) | Holon.PRNG | 335.68 | 19.9 | 2.98 | 0.012x |  |
| 25 | 1991 | MIXMAX (N=17) | Holon.PRNG | 368.75 | 22.7 | 2.71 | 0.011x |  |
| 26 | 1996 | ISAAC | Holon.CSPRNG | 4678.81 | 28.5 | 0.214 | 0.00085x | cryptographic; refills 256 words at a time |
| 27 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 4794.46 | 22.9 | 0.209 | 0.00083x |  |
| 28 | 1996 | ISAAC-64 | Holon.CSPRNG | 9168.58 | 15.8 | 0.109 | 0.00044x | cryptographic; refills 256 words at a time |
| 29 | 1997 | CMWC (4096) | Holon.PRNG | 14410.18 | 3.3 | 0.069 | 0.00028x |  |
| 30 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 16776.19 | 20.7 | 0.060 | 0.00024x | bit generator; wide M takes the shift-add MulMod path |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
