# PRNG benchmark

- Delphi (CompilerVersion 37.0), x86_64-windows (64-bit), optimization on
- Windows 11 (Version 25H2, OS Build 26200.10251, 64-bit Edition)
- CPU: AMD Ryzen 5 3600 6-Core Processor (AuthenticAMD, family 23 model 113 stepping 0), 6 logical processors
- CPU features: x86-64 SSE2 SSE3 SSSE3 SSE4.1 SSE4.2 POPCNT AVX AVX2 FMA F16C BMI1 BMI2 ADX AES-NI PCLMUL SHA RDRAND RDSEED
- 9 samples x ~250 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 2.54 | 11.7 | 393.6 | 1574.5 | 1.37x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 | 2014 | SplitMix | Holon.PRNG | 2.55 | 15.6 | 392.7 | 1570.6 | 1.37x |  |
| 3 | 2017 | Mulberry32 | Holon.PRNG | 3.30 | 13.6 | 303.2 | 1212.8 | 1.06x |  |
| 4 | 2014 | PCG32 | Holon.PRNG | 3.41 | 13.6 | 292.9 | 1171.6 | 1.02x |  |
| 5 |  | RTL Random (Integer) | RTL | 3.49 | 19.4 | 286.6 | 1146.3 | 1.00x | Delphi: 32-bit LCG behind it; 31-bit range |
| 6 |  | RTL Random (Float) | RTL | 3.55 | 13.9 | 281.5 | 1126.0 | 0.982x | Extended/Double in [0, 1) |
| 7 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 3.75 | 15.4 | 266.8 | 1067.2 | 0.931x |  |
| 8 | 2018 | xorshiftr+ | Holon.PRNG | 3.89 | 14.9 | 256.8 | 1027.1 | 0.896x |  |
| 9 | 2007 | JSF | Holon.PRNG | 3.90 | 13.9 | 256.7 | 1026.7 | 0.896x |  |
| 10 | 2017 | Middle-Square Weyl | Holon.PRNG | 3.95 | 18.5 | 253.5 | 1013.8 | 0.884x |  |
| 11 | 1994 | Multiply-with-carry | Holon.PRNG | 3.99 | 14.8 | 250.7 | 1002.9 | 0.875x |  |
| 12 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 4.07 | 12.1 | 245.8 | 983.4 | 0.858x |  |
| 13 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 4.08 | 13.7 | 245.1 | 980.2 | 0.855x | 31-bit output |
| 14 | 2018 | Xoroshiro128+ | Holon.PRNG | 4.18 | 8.4 | 239.3 | 957.0 | 0.835x |  |
| 15 | 1997 | CMWC (4096) | Holon.PRNG | 4.61 | 13.4 | 217.0 | 867.9 | 0.757x |  |
| 16 | 2020 | Squares | Holon.PRNG | 4.68 | 10.9 | 213.8 | 855.1 | 0.746x |  |
| 17 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 4.72 | 17.9 | 211.8 | 847.3 | 0.739x |  |
| 18 | 1993 | KISS | Holon.PRNG | 4.75 | 15.2 | 210.5 | 841.9 | 0.734x |  |
| 19 | 1991 | Add-with-carry | Holon.PRNG | 4.77 | 14.4 | 209.6 | 838.4 | 0.731x |  |
| 20 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 4.78 | 13.8 | 209.4 | 837.6 | 0.731x |  |
| 21 | 1958 | LCG (ranqd1) | Holon.PRNG | 4.97 | 14.6 | 201.4 | 805.6 | 0.703x |  |
| 22 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 5.96 | 8.5 | 167.8 | 671.3 | 0.586x |  |
| 23 | 1991 | MIXMAX (N=17) | Holon.PRNG | 6.49 | 9.9 | 154.0 | 616.1 | 0.538x |  |
| 24 | 1996 | ISAAC | Holon.CSPRNG | 8.27 | 15.0 | 120.9 | 483.5 | 0.422x | cryptographic; refills 256 words at a time |
| 25 | 1996 | ISAAC-64 | Holon.CSPRNG | 8.90 | 15.0 | 112.3 | 449.3 | 0.392x | cryptographic; refills 256 words at a time |
| 26 | 1991 | Subtract-with-borrow | Holon.PRNG | 10.25 | 16.0 | 97.57 | 390.3 | 0.340x |  |
| 27 | 1989 | ACORN (order 10) | Holon.PRNG | 11.00 | 10.3 | 90.94 | 363.7 | 0.317x |  |
| 28 | 1946 | Middle-square (8 digits) | Holon.PRNG | 19.65 | 14.3 | 50.90 | 203.6 | 0.178x | output < 10^8, not full 32-bit |
| 29 | 2016 | RCB | Holon.PRNG | 28.75 | 15.4 | 34.79 | 139.1 | 0.121x |  |
| 30 | 1965 | LFSR | Holon.PRNG | 59.59 | 16.8 | 16.78 | 67.13 | 0.059x | bit generator: 32 steps per Next |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 7045.89 | 13.7 | 0.142 | 0.568 | 0.00050x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2014 | SplitMix | Holon.PRNG | 2.73 | 7.2 | 366.6 | 2932.5 | 1.28x |  |
| 2 | 2018 | Xoroshiro128+ | Holon.PRNG | 3.68 | 16.1 | 272.0 | 2176.3 | 0.949x |  |
| 3 | 2018 | xorshiftr+ | Holon.PRNG | 3.72 | 12.7 | 268.6 | 2148.8 | 0.937x |  |
| 4 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 3.94 | 12.9 | 253.8 | 2030.5 | 0.886x |  |
| 5 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 4.11 | 17.5 | 243.4 | 1947.2 | 0.849x |  |
| 6 | 1996 | ISAAC-64 | Holon.CSPRNG | 8.88 | 15.4 | 112.7 | 901.3 | 0.393x | cryptographic; refills 256 words at a time |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 |  | RTL Random (Integer) | RTL | 4.61 | 16.2 | 216.8 | 1.00x | Delphi: 32-bit LCG behind it; 31-bit range |
| 2 |  | Baseline (counter) | Baseline | 66.73 | 11.4 | 14.98 | 0.069x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 3 | 2020 | Squares | Holon.PRNG | 72.18 | 16.1 | 13.85 | 0.064x |  |
| 4 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 73.50 | 13.8 | 13.61 | 0.063x | 31-bit output |
| 5 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 74.68 | 14.2 | 13.39 | 0.062x |  |
| 6 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 77.47 | 18.4 | 12.91 | 0.060x |  |
| 7 | 2014 | PCG32 | Holon.PRNG | 78.07 | 17.2 | 12.81 | 0.059x |  |
| 8 | 2017 | Mulberry32 | Holon.PRNG | 78.44 | 7.1 | 12.75 | 0.059x |  |
| 9 | 2014 | SplitMix | Holon.PRNG | 78.85 | 10.5 | 12.68 | 0.058x |  |
| 10 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 85.35 | 8.3 | 11.72 | 0.054x |  |
| 11 | 1994 | Multiply-with-carry | Holon.PRNG | 85.83 | 12.5 | 11.65 | 0.054x |  |
| 12 | 1946 | Middle-square (8 digits) | Holon.PRNG | 86.21 | 11.3 | 11.60 | 0.053x | output < 10^8, not full 32-bit |
| 13 | 2018 | Xoroshiro128+ | Holon.PRNG | 87.73 | 10.9 | 11.40 | 0.053x |  |
| 14 | 1993 | KISS | Holon.PRNG | 91.54 | 16.3 | 10.92 | 0.050x |  |
| 15 | 2017 | Middle-Square Weyl | Holon.PRNG | 96.26 | 17.5 | 10.39 | 0.048x |  |
| 16 | 2018 | xorshiftr+ | Holon.PRNG | 97.07 | 18.6 | 10.30 | 0.048x |  |
| 17 | 2016 | RCB | Holon.PRNG | 104.73 | 7.2 | 9.55 | 0.044x |  |
| 18 | 1965 | LFSR | Holon.PRNG | 113.30 | 15.5 | 8.83 | 0.041x | bit generator: 32 steps per Next |
| 19 | 1989 | ACORN (order 10) | Holon.PRNG | 143.94 | 11.1 | 6.95 | 0.032x |  |
| 20 | 2007 | JSF | Holon.PRNG | 148.54 | 12.3 | 6.73 | 0.031x |  |
| 21 | 1958 | LCG (ranqd1) | Holon.PRNG | 189.64 | 18.3 | 5.27 | 0.024x |  |
| 22 | 1991 | Add-with-carry | Holon.PRNG | 199.95 | 19.3 | 5.00 | 0.023x |  |
| 23 | 1991 | Subtract-with-borrow | Holon.PRNG | 219.72 | 12.0 | 4.55 | 0.021x |  |
| 24 | 1991 | MIXMAX (N=17) | Holon.PRNG | 229.53 | 13.6 | 4.36 | 0.020x |  |
| 25 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 341.55 | 15.0 | 2.93 | 0.014x |  |
| 26 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 3659.70 | 12.5 | 0.273 | 0.00126x |  |
| 27 | 1996 | ISAAC | Holon.CSPRNG | 4354.24 | 16.3 | 0.230 | 0.00106x | cryptographic; refills 256 words at a time |
| 28 | 1996 | ISAAC-64 | Holon.CSPRNG | 4468.07 | 19.8 | 0.224 | 0.00103x | cryptographic; refills 256 words at a time |
| 29 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 7542.88 | 16.8 | 0.133 | 0.00061x | bit generator; wide M takes the shift-add MulMod path |
| 30 | 1997 | CMWC (4096) | Holon.PRNG | 18330.23 | 8.9 | 0.055 | 0.00025x |  |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
