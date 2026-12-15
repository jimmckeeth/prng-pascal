# PRNG benchmark

- Delphi (CompilerVersion 37.0), x86_64-windows (64-bit), optimization on
- Windows 11 (Version 25H2, OS Build 26200.10251, 64-bit Edition)
- CPU: AMD Ryzen 5 3600 6-Core Processor (AuthenticAMD, family 23 model 113 stepping 0), 6 logical processors
- CPU features: x86-64 SSE2 SSE3 SSSE3 SSE4.1 SSE4.2 POPCNT AVX AVX2 FMA F16C BMI1 BMI2 ADX AES-NI PCLMUL SHA RDRAND RDSEED
- 5 samples x ~100 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 2.31 | 17.6 | 432.9 | 1731.5 | 1.37x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 | 2014 | SplitMix | Holon.PRNG | 2.35 | 31.2 | 424.6 | 1698.5 | 1.35x |  |
| 3 | 2017 | Mulberry32 | Holon.PRNG | 2.57 | 15.6 | 389.6 | 1558.4 | 1.24x |  |
| 4 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 2.75 | 18.4 | 364.0 | 1456.2 | 1.16x |  |
| 5 | 1958 | LCG (ranqd1) | Holon.PRNG | 3.05 | 12.9 | 327.4 | 1309.6 | 1.04x |  |
| 6 |  | RTL Random (Integer) | RTL | 3.17 | 8.7 | 315.0 | 1260.2 | 1.00x | Delphi: 32-bit LCG behind it; 31-bit range |
| 7 | 1994 | Multiply-with-carry | Holon.PRNG | 3.26 | 27.9 | 307.1 | 1228.5 | 0.975x |  |
| 8 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 3.51 | 20.2 | 284.9 | 1139.4 | 0.904x |  |
| 9 |  | RTL Random (Float) | RTL | 3.61 | 15.9 | 277.3 | 1109.2 | 0.880x | Extended/Double in [0, 1) |
| 10 | 2018 | xorshiftr+ | Holon.PRNG | 3.61 | 12.2 | 277.1 | 1108.2 | 0.879x |  |
| 11 | 2014 | PCG32 | Holon.PRNG | 3.61 | 25.9 | 277.0 | 1108.1 | 0.879x |  |
| 12 | 1997 | CMWC (4096) | Holon.PRNG | 3.63 | 28.2 | 275.3 | 1101.2 | 0.874x |  |
| 13 | 2007 | JSF | Holon.PRNG | 3.80 | 18.9 | 263.2 | 1052.7 | 0.835x |  |
| 14 | 2017 | Middle-Square Weyl | Holon.PRNG | 4.20 | 17.2 | 237.9 | 951.8 | 0.755x |  |
| 15 | 2018 | Xoroshiro128+ | Holon.PRNG | 4.24 | 24.7 | 235.9 | 943.6 | 0.749x |  |
| 16 | 2020 | Squares | Holon.PRNG | 4.24 | 7.2 | 235.6 | 942.6 | 0.748x |  |
| 17 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 4.40 | 13.7 | 227.4 | 909.8 | 0.722x |  |
| 18 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 4.41 | 17.1 | 226.9 | 907.4 | 0.720x | 31-bit output |
| 19 | 1993 | KISS | Holon.PRNG | 5.44 | 25.3 | 183.8 | 735.2 | 0.583x |  |
| 20 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 5.44 | 22.2 | 183.7 | 734.6 | 0.583x |  |
| 21 | 1991 | Add-with-carry | Holon.PRNG | 5.65 | 18.0 | 177.0 | 708.0 | 0.562x |  |
| 22 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 5.99 | 15.0 | 167.0 | 667.9 | 0.530x |  |
| 23 | 1991 | MIXMAX (N=17) | Holon.PRNG | 6.48 | 14.6 | 154.3 | 617.4 | 0.490x |  |
| 24 | 1996 | ISAAC | Holon.CSPRNG | 7.38 | 19.8 | 135.5 | 542.2 | 0.430x | cryptographic; refills 256 words at a time |
| 25 | 1991 | Subtract-with-borrow | Holon.PRNG | 7.49 | 28.7 | 133.5 | 534.1 | 0.424x |  |
| 26 | 1989 | ACORN (order 10) | Holon.PRNG | 8.41 | 14.7 | 118.9 | 475.5 | 0.377x |  |
| 27 | 1996 | ISAAC-64 | Holon.CSPRNG | 12.01 | 20.6 | 83.24 | 332.9 | 0.264x | cryptographic; refills 256 words at a time |
| 28 | 1946 | Middle-square (8 digits) | Holon.PRNG | 17.11 | 27.5 | 58.44 | 233.8 | 0.186x | output < 10^8, not full 32-bit |
| 29 | 2016 | RCB | Holon.PRNG | 23.61 | 33.0 | 42.36 | 169.4 | 0.134x |  |
| 30 | 1965 | LFSR | Holon.PRNG | 61.53 | 15.6 | 16.25 | 65.01 | 0.052x | bit generator: 32 steps per Next |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 10170.14 | 10.4 | 0.098 | 0.393 | 0.00031x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2014 | SplitMix | Holon.PRNG | 2.70 | 10.7 | 370.5 | 2964.3 | 1.18x |  |
| 2 | 2018 | xorshiftr+ | Holon.PRNG | 2.89 | 16.9 | 346.1 | 2768.9 | 1.10x |  |
| 3 | 2018 | Xoroshiro128+ | Holon.PRNG | 3.60 | 26.4 | 278.0 | 2224.0 | 0.882x |  |
| 4 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 3.98 | 22.2 | 251.0 | 2008.4 | 0.797x |  |
| 5 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 4.89 | 12.6 | 204.6 | 1637.0 | 0.649x |  |
| 6 | 1996 | ISAAC-64 | Holon.CSPRNG | 8.89 | 13.6 | 112.5 | 900.3 | 0.357x | cryptographic; refills 256 words at a time |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 |  | RTL Random (Integer) | RTL | 4.62 | 21.6 | 216.5 | 1.00x | Delphi: 32-bit LCG behind it; 31-bit range |
| 2 | 2020 | Squares | Holon.PRNG | 57.79 | 26.2 | 17.30 | 0.080x |  |
| 3 | 2014 | SplitMix | Holon.PRNG | 63.88 | 27.3 | 15.65 | 0.072x |  |
| 4 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 63.98 | 19.8 | 15.63 | 0.072x | 31-bit output |
| 5 | 2018 | xorshiftr+ | Holon.PRNG | 65.05 | 23.5 | 15.37 | 0.071x |  |
| 6 | 2017 | Mulberry32 | Holon.PRNG | 65.36 | 22.9 | 15.30 | 0.071x |  |
| 7 | 2018 | Xoroshiro128+ | Holon.PRNG | 69.73 | 28.2 | 14.34 | 0.066x |  |
| 8 | 1994 | Multiply-with-carry | Holon.PRNG | 71.47 | 17.8 | 13.99 | 0.065x |  |
| 9 |  | Baseline (counter) | Baseline | 72.53 | 17.4 | 13.79 | 0.064x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 10 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 73.92 | 7.5 | 13.53 | 0.062x |  |
| 11 | 1993 | KISS | Holon.PRNG | 76.21 | 18.9 | 13.12 | 0.061x |  |
| 12 | 2017 | Middle-Square Weyl | Holon.PRNG | 78.32 | 25.6 | 12.77 | 0.059x |  |
| 13 | 2014 | PCG32 | Holon.PRNG | 81.45 | 22.2 | 12.28 | 0.057x |  |
| 14 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 96.31 | 18.1 | 10.38 | 0.048x |  |
| 15 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 100.55 | 23.0 | 9.94 | 0.046x |  |
| 16 | 1946 | Middle-square (8 digits) | Holon.PRNG | 114.97 | 22.6 | 8.70 | 0.040x | output < 10^8, not full 32-bit |
| 17 | 2016 | RCB | Holon.PRNG | 119.46 | 7.3 | 8.37 | 0.039x |  |
| 18 | 1965 | LFSR | Holon.PRNG | 141.36 | 12.3 | 7.07 | 0.033x | bit generator: 32 steps per Next |
| 19 | 1958 | LCG (ranqd1) | Holon.PRNG | 154.57 | 5.3 | 6.47 | 0.030x |  |
| 20 | 2007 | JSF | Holon.PRNG | 169.40 | 20.7 | 5.90 | 0.027x |  |
| 21 | 1989 | ACORN (order 10) | Holon.PRNG | 171.36 | 23.3 | 5.84 | 0.027x |  |
| 22 | 1991 | Subtract-with-borrow | Holon.PRNG | 182.97 | 24.7 | 5.47 | 0.025x |  |
| 23 | 1991 | MIXMAX (N=17) | Holon.PRNG | 189.84 | 21.5 | 5.27 | 0.024x |  |
| 24 | 1991 | Add-with-carry | Holon.PRNG | 244.27 | 20.4 | 4.09 | 0.019x |  |
| 25 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 277.96 | 24.0 | 3.60 | 0.017x |  |
| 26 | 1996 | ISAAC | Holon.CSPRNG | 3219.86 | 22.8 | 0.311 | 0.00143x | cryptographic; refills 256 words at a time |
| 27 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 4303.47 | 18.5 | 0.232 | 0.00107x |  |
| 28 | 1996 | ISAAC-64 | Holon.CSPRNG | 4543.25 | 20.3 | 0.220 | 0.00102x | cryptographic; refills 256 words at a time |
| 29 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 5723.67 | 33.9 | 0.175 | 0.00081x | bit generator; wide M takes the shift-add MulMod path |
| 30 | 1997 | CMWC (4096) | Holon.PRNG | 15867.61 | 17.3 | 0.063 | 0.00029x |  |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
