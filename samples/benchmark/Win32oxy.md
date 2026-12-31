# PRNG benchmark

- Oxygene (Elements Island, ebuild), i386-windows (32-bit), optimization on
- CPU: AMD64 Family 23 Model 113 Stepping 0, AuthenticAMD
- 9 samples x ~250 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 2.63 | 10.5 | 379.8 | 1519.2 | 1.81x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 | 2017 | Mulberry32 | Holon.PRNG | 3.68 | 8.5 | 271.8 | 1087.1 | 1.30x |  |
| 3 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 3.82 | 10.8 | 261.7 | 1047.0 | 1.25x |  |
| 4 | 1994 | Multiply-with-carry | Holon.PRNG | 4.13 | 12.5 | 242.2 | 968.8 | 1.15x |  |
| 5 | 2007 | JSF | Holon.PRNG | 4.26 | 18.2 | 234.7 | 938.9 | 1.12x |  |
| 6 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 4.28 | 16.0 | 233.9 | 935.4 | 1.11x |  |
| 7 |  | RTL Random (Integer) | RTL | 4.77 | 12.8 | 209.8 | 839.3 | 1.00x | Oxygene: the Elements RTL Random class; 31-bit range |
| 8 | 2014 | PCG32 | Holon.PRNG | 4.87 | 11.3 | 205.3 | 821.2 | 0.978x |  |
| 9 | 2017 | Middle-Square Weyl | Holon.PRNG | 5.02 | 14.3 | 199.3 | 797.2 | 0.950x |  |
| 10 | 1991 | Subtract-with-borrow | Holon.PRNG | 5.17 | 6.5 | 193.6 | 774.4 | 0.923x |  |
| 11 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 5.20 | 11.7 | 192.5 | 770.0 | 0.917x |  |
| 12 | 1993 | KISS | Holon.PRNG | 5.55 | 11.6 | 180.3 | 721.0 | 0.859x |  |
| 13 | 2018 | xorshiftr+ | Holon.PRNG | 5.66 | 13.9 | 176.6 | 706.6 | 0.842x |  |
| 14 | 1991 | Add-with-carry | Holon.PRNG | 6.03 | 11.3 | 166.0 | 663.8 | 0.791x |  |
| 15 | 1958 | LCG (ranqd1) | Holon.PRNG | 6.16 | 11.4 | 162.2 | 648.9 | 0.773x |  |
| 16 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 6.59 | 11.1 | 151.8 | 607.1 | 0.723x |  |
| 17 | 1997 | CMWC (4096) | Holon.PRNG | 6.86 | 15.6 | 145.7 | 582.8 | 0.694x |  |
| 18 | 1996 | ISAAC-64 | Holon.CSPRNG | 7.06 | 10.3 | 141.7 | 566.9 | 0.675x | cryptographic; refills 256 words at a time |
| 19 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 7.12 | 11.6 | 140.4 | 561.6 | 0.669x | 31-bit output |
| 20 | 1996 | ISAAC | Holon.CSPRNG | 7.15 | 17.8 | 139.9 | 559.7 | 0.667x | cryptographic; refills 256 words at a time |
| 21 | 2014 | SplitMix | Holon.PRNG | 7.25 | 14.8 | 138.0 | 552.0 | 0.658x |  |
| 22 | 2018 | Xoroshiro128+ | Holon.PRNG | 8.20 | 13.0 | 122.0 | 487.8 | 0.581x |  |
| 23 |  | RTL Random (Float) | RTL | 8.77 | 10.7 | 114.0 | 455.9 | 0.543x | Extended/Double in [0, 1) |
| 24 | 1991 | MIXMAX (N=17) | Holon.PRNG | 9.35 | 10.3 | 106.9 | 427.6 | 0.509x |  |
| 25 | 2020 | Squares | Holon.PRNG | 9.82 | 15.0 | 101.8 | 407.4 | 0.485x |  |
| 26 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 13.10 | 15.5 | 76.31 | 305.2 | 0.364x |  |
| 27 | 1989 | ACORN (order 10) | Holon.PRNG | 19.04 | 11.6 | 52.51 | 210.1 | 0.250x |  |
| 28 | 2016 | RCB | Holon.PRNG | 20.46 | 13.2 | 48.87 | 195.5 | 0.233x |  |
| 29 | 1965 | LFSR | Holon.PRNG | 40.80 | 6.7 | 24.51 | 98.03 | 0.117x | bit generator: 32 steps per Next |
| 30 | 1946 | Middle-square (8 digits) | Holon.PRNG | 224.64 | 11.8 | 4.45 | 17.81 | 0.021x | output < 10^8, not full 32-bit |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 16320.95 | 15.1 | 0.061 | 0.245 | 0.00029x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2014 | SplitMix | Holon.PRNG | 1.40 | 12.5 | 715.8 | 5726.6 | 3.41x |  |
| 2 | 2018 | xorshiftr+ | Holon.PRNG | 3.71 | 8.0 | 269.5 | 2156.1 | 1.28x |  |
| 3 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 3.88 | 10.3 | 257.5 | 2059.6 | 1.23x |  |
| 4 | 1996 | ISAAC-64 | Holon.CSPRNG | 5.37 | 13.9 | 186.4 | 1490.9 | 0.888x | cryptographic; refills 256 words at a time |
| 5 | 2018 | Xoroshiro128+ | Holon.PRNG | 5.44 | 8.6 | 183.7 | 1469.4 | 0.875x |  |
| 6 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 8.30 | 11.9 | 120.4 | 963.4 | 0.574x |  |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 |  | RTL Random (Integer) | RTL | 70.80 | 8.5 | 14.12 | 1.00x | Oxygene: the Elements RTL Random class; 31-bit range |
| 2 |  | Baseline (counter) | Baseline | 100.32 | 12.1 | 9.97 | 0.706x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 3 | 1993 | KISS | Holon.PRNG | 110.87 | 17.0 | 9.02 | 0.639x |  |
| 4 | 2017 | Mulberry32 | Holon.PRNG | 131.66 | 12.5 | 7.60 | 0.538x |  |
| 5 | 1965 | LFSR | Holon.PRNG | 140.45 | 14.8 | 7.12 | 0.504x | bit generator: 32 steps per Next |
| 6 | 1994 | Multiply-with-carry | Holon.PRNG | 145.37 | 12.5 | 6.88 | 0.487x |  |
| 7 | 2016 | RCB | Holon.PRNG | 146.36 | 9.6 | 6.83 | 0.484x |  |
| 8 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 161.82 | 5.7 | 6.18 | 0.438x | 31-bit output |
| 9 | 2014 | SplitMix | Holon.PRNG | 162.92 | 9.9 | 6.14 | 0.435x |  |
| 10 | 2020 | Squares | Holon.PRNG | 167.27 | 11.8 | 5.98 | 0.423x |  |
| 11 | 2018 | xorshiftr+ | Holon.PRNG | 185.70 | 8.4 | 5.38 | 0.381x |  |
| 12 | 2014 | PCG32 | Holon.PRNG | 193.57 | 10.2 | 5.17 | 0.366x |  |
| 13 | 2017 | Middle-Square Weyl | Holon.PRNG | 201.05 | 10.6 | 4.97 | 0.352x |  |
| 14 | 2018 | Xoroshiro128+ | Holon.PRNG | 206.53 | 12.9 | 4.84 | 0.343x |  |
| 15 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 217.82 | 11.6 | 4.59 | 0.325x |  |
| 16 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 227.21 | 13.8 | 4.40 | 0.312x |  |
| 17 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 228.56 | 6.5 | 4.38 | 0.310x |  |
| 18 | 2007 | JSF | Holon.PRNG | 231.74 | 11.8 | 4.32 | 0.306x |  |
| 19 | 1958 | LCG (ranqd1) | Holon.PRNG | 267.01 | 9.0 | 3.75 | 0.265x |  |
| 20 | 1946 | Middle-square (8 digits) | Holon.PRNG | 329.07 | 13.7 | 3.04 | 0.215x | output < 10^8, not full 32-bit |
| 21 | 1991 | Subtract-with-borrow | Holon.PRNG | 486.82 | 8.0 | 2.05 | 0.145x |  |
| 22 | 1989 | ACORN (order 10) | Holon.PRNG | 488.45 | 9.0 | 2.05 | 0.145x |  |
| 23 | 1991 | Add-with-carry | Holon.PRNG | 496.74 | 14.0 | 2.01 | 0.143x |  |
| 24 | 1991 | MIXMAX (N=17) | Holon.PRNG | 718.64 | 9.9 | 1.39 | 0.099x |  |
| 25 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 891.65 | 8.0 | 1.12 | 0.079x |  |
| 26 | 1996 | ISAAC | Holon.CSPRNG | 11958.29 | 13.7 | 0.084 | 0.00592x | cryptographic; refills 256 words at a time |
| 27 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 12482.34 | 16.2 | 0.080 | 0.00567x |  |
| 28 | 1996 | ISAAC-64 | Holon.CSPRNG | 14999.19 | 6.8 | 0.067 | 0.00472x | cryptographic; refills 256 words at a time |
| 29 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 15882.57 | 10.0 | 0.063 | 0.00446x | bit generator; wide M takes the shift-add MulMod path |
| 30 | 1997 | CMWC (4096) | Holon.PRNG | 45649.31 | 11.4 | 0.022 | 0.00155x |  |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
