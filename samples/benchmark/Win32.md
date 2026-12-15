# PRNG benchmark

- Delphi (CompilerVersion 37.0), i386-windows (32-bit), optimization on
- Windows 11 (Version 25H2, OS Build 26200.10251, 64-bit Edition)
- CPU: AMD Ryzen 5 3600 6-Core Processor (AuthenticAMD, family 23 model 113 stepping 0), 6 logical processors
- CPU features: x86-64 SSE2 SSE3 SSSE3 SSE4.1 SSE4.2 POPCNT AVX AVX2 FMA F16C BMI1 BMI2 ADX AES-NI PCLMUL SHA RDRAND RDSEED
- 9 samples x ~250 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 2.47 | 17.9 | 405.1 | 1620.4 | 1.69x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 | 2017 | Mulberry32 | Holon.PRNG | 3.94 | 19.4 | 254.1 | 1016.3 | 1.06x |  |
| 3 |  | RTL Random (Integer) | RTL | 4.16 | 14.7 | 240.2 | 961.0 | 1.00x | Delphi: 32-bit LCG behind it; 31-bit range |
| 4 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 4.45 | 14.1 | 224.7 | 898.8 | 0.935x |  |
| 5 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 4.48 | 16.8 | 223.3 | 893.3 | 0.930x |  |
| 6 | 1993 | KISS | Holon.PRNG | 4.54 | 11.1 | 220.3 | 881.1 | 0.917x |  |
| 7 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 4.91 | 16.2 | 203.6 | 814.2 | 0.847x |  |
| 8 | 1991 | Add-with-carry | Holon.PRNG | 5.83 | 11.4 | 171.6 | 686.3 | 0.714x |  |
| 9 | 2007 | JSF | Holon.PRNG | 5.98 | 10.8 | 167.3 | 669.2 | 0.696x |  |
| 10 | 2018 | xorshiftr+ | Holon.PRNG | 7.41 | 13.1 | 134.9 | 539.6 | 0.561x |  |
| 11 | 1994 | Multiply-with-carry | Holon.PRNG | 7.72 | 12.0 | 129.5 | 518.2 | 0.539x |  |
| 12 | 2017 | Middle-Square Weyl | Holon.PRNG | 8.09 | 18.7 | 123.7 | 494.7 | 0.515x |  |
| 13 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 8.75 | 6.3 | 114.2 | 457.0 | 0.476x | 31-bit output |
| 14 | 1997 | CMWC (4096) | Holon.PRNG | 8.78 | 21.5 | 113.8 | 455.4 | 0.474x |  |
| 15 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 8.88 | 11.5 | 112.6 | 450.3 | 0.469x |  |
| 16 | 2014 | PCG32 | Holon.PRNG | 9.31 | 11.9 | 107.4 | 429.6 | 0.447x |  |
| 17 | 1996 | ISAAC | Holon.CSPRNG | 9.71 | 12.4 | 103.0 | 412.0 | 0.429x | cryptographic; refills 256 words at a time |
| 18 | 1958 | LCG (ranqd1) | Holon.PRNG | 9.72 | 8.9 | 102.9 | 411.7 | 0.428x |  |
| 19 | 2014 | SplitMix | Holon.PRNG | 10.74 | 20.2 | 93.11 | 372.4 | 0.388x |  |
| 20 | 2018 | Xoroshiro128+ | Holon.PRNG | 11.11 | 12.6 | 89.97 | 359.9 | 0.375x |  |
| 21 | 1991 | Subtract-with-borrow | Holon.PRNG | 14.19 | 13.6 | 70.49 | 281.9 | 0.293x |  |
| 22 |  | RTL Random (Float) | RTL | 15.54 | 12.0 | 64.36 | 257.5 | 0.268x | Extended/Double in [0, 1) |
| 23 | 1996 | ISAAC-64 | Holon.CSPRNG | 16.17 | 15.2 | 61.84 | 247.4 | 0.257x | cryptographic; refills 256 words at a time |
| 24 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 18.87 | 20.2 | 52.99 | 212.0 | 0.221x |  |
| 25 | 1991 | MIXMAX (N=17) | Holon.PRNG | 19.78 | 11.4 | 50.56 | 202.3 | 0.210x |  |
| 26 | 1989 | ACORN (order 10) | Holon.PRNG | 22.49 | 13.1 | 44.47 | 177.9 | 0.185x |  |
| 27 | 2020 | Squares | Holon.PRNG | 23.88 | 15.6 | 41.87 | 167.5 | 0.174x |  |
| 28 | 2016 | RCB | Holon.PRNG | 44.94 | 9.0 | 22.25 | 89.01 | 0.093x |  |
| 29 | 1965 | LFSR | Holon.PRNG | 50.75 | 14.3 | 19.70 | 78.81 | 0.082x | bit generator: 32 steps per Next |
| 30 | 1946 | Middle-square (8 digits) | Holon.PRNG | 220.60 | 22.3 | 4.53 | 18.13 | 0.019x | output < 10^8, not full 32-bit |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 19596.02 | 13.9 | 0.051 | 0.204 | 0.00021x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2018 | xorshiftr+ | Holon.PRNG | 7.19 | 14.0 | 139.1 | 1113.1 | 0.579x |  |
| 2 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 8.23 | 19.1 | 121.6 | 972.4 | 0.506x |  |
| 3 | 2018 | Xoroshiro128+ | Holon.PRNG | 9.32 | 12.5 | 107.3 | 858.3 | 0.447x |  |
| 4 | 2014 | SplitMix | Holon.PRNG | 9.93 | 10.8 | 100.7 | 805.4 | 0.419x |  |
| 5 | 1996 | ISAAC-64 | Holon.CSPRNG | 14.63 | 8.8 | 68.35 | 546.8 | 0.284x | cryptographic; refills 256 words at a time |
| 6 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 19.72 | 11.1 | 50.72 | 405.7 | 0.211x |  |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 |  | RTL Random (Integer) | RTL | 6.06 | 15.9 | 165.0 | 1.00x | Delphi: 32-bit LCG behind it; 31-bit range |
| 2 |  | Baseline (counter) | Baseline | 68.88 | 12.1 | 14.52 | 0.088x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 3 | 2017 | Mulberry32 | Holon.PRNG | 70.84 | 15.1 | 14.12 | 0.086x |  |
| 4 | 2017 | Middle-Square Weyl | Holon.PRNG | 78.84 | 18.5 | 12.68 | 0.077x |  |
| 5 | 1994 | Multiply-with-carry | Holon.PRNG | 80.34 | 13.1 | 12.45 | 0.075x |  |
| 6 | 2014 | PCG32 | Holon.PRNG | 81.72 | 22.3 | 12.24 | 0.074x |  |
| 7 | 2014 | SplitMix | Holon.PRNG | 82.86 | 11.4 | 12.07 | 0.073x |  |
| 8 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 85.00 | 15.5 | 11.76 | 0.071x | 31-bit output |
| 9 | 2020 | Squares | Holon.PRNG | 85.85 | 16.6 | 11.65 | 0.071x |  |
| 10 | 2018 | Xoroshiro128+ | Holon.PRNG | 87.62 | 20.7 | 11.41 | 0.069x |  |
| 11 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 89.20 | 12.9 | 11.21 | 0.068x |  |
| 12 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 91.35 | 16.8 | 10.95 | 0.066x |  |
| 13 | 1993 | KISS | Holon.PRNG | 91.62 | 14.6 | 10.91 | 0.066x |  |
| 14 | 2018 | xorshiftr+ | Holon.PRNG | 97.68 | 10.5 | 10.24 | 0.062x |  |
| 15 | 2016 | RCB | Holon.PRNG | 117.64 | 11.2 | 8.50 | 0.052x |  |
| 16 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 125.99 | 11.8 | 7.94 | 0.048x |  |
| 17 | 1965 | LFSR | Holon.PRNG | 138.38 | 10.4 | 7.23 | 0.044x | bit generator: 32 steps per Next |
| 18 | 1991 | Subtract-with-borrow | Holon.PRNG | 188.89 | 14.3 | 5.29 | 0.032x |  |
| 19 | 2007 | JSF | Holon.PRNG | 193.86 | 15.0 | 5.16 | 0.031x |  |
| 20 | 1991 | Add-with-carry | Holon.PRNG | 247.77 | 13.1 | 4.04 | 0.024x |  |
| 21 | 1946 | Middle-square (8 digits) | Holon.PRNG | 249.40 | 10.3 | 4.01 | 0.024x | output < 10^8, not full 32-bit |
| 22 | 1958 | LCG (ranqd1) | Holon.PRNG | 250.02 | 14.0 | 4.00 | 0.024x |  |
| 23 | 1989 | ACORN (order 10) | Holon.PRNG | 283.06 | 15.0 | 3.53 | 0.021x |  |
| 24 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 364.95 | 13.5 | 2.74 | 0.017x |  |
| 25 | 1991 | MIXMAX (N=17) | Holon.PRNG | 522.59 | 6.6 | 1.91 | 0.012x |  |
| 26 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 4992.93 | 9.9 | 0.200 | 0.00121x |  |
| 27 | 1996 | ISAAC | Holon.CSPRNG | 5650.24 | 21.9 | 0.177 | 0.00107x | cryptographic; refills 256 words at a time |
| 28 | 1996 | ISAAC-64 | Holon.CSPRNG | 9495.83 | 13.9 | 0.105 | 0.00064x | cryptographic; refills 256 words at a time |
| 29 | 1997 | CMWC (4096) | Holon.PRNG | 15043.29 | 14.4 | 0.066 | 0.00040x |  |
| 30 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 18403.44 | 15.3 | 0.054 | 0.00033x | bit generator; wide M takes the shift-add MulMod path |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
