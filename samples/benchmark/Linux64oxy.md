# PRNG benchmark

- Oxygene (Elements Island, ebuild), x86_64-linux (64-bit), optimization on
- CPU: AMD Ryzen 5 3600 6-Core Processor
- 5 samples x ~100 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 1.98 | 0.4 | 504.1 | 2016.5 | 1.76x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 | 2014 | SplitMix | Holon.PRNG | 2.21 | 0.4 | 453.4 | 1813.6 | 1.58x |  |
| 3 | 2017 | Mulberry32 | Holon.PRNG | 2.26 | 0.4 | 441.6 | 1766.3 | 1.54x |  |
| 4 | 2018 | xorshiftr+ | Holon.PRNG | 2.70 | 0.2 | 369.7 | 1478.8 | 1.29x |  |
| 5 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 2.74 | 3.5 | 365.2 | 1460.7 | 1.27x |  |
| 6 | 2014 | PCG32 | Holon.PRNG | 2.80 | 5.4 | 357.0 | 1428.0 | 1.24x |  |
| 7 | 1994 | Multiply-with-carry | Holon.PRNG | 2.82 | 0.3 | 355.0 | 1419.9 | 1.24x |  |
| 8 | 1997 | CMWC (4096) | Holon.PRNG | 2.93 | 0.2 | 341.2 | 1365.0 | 1.19x |  |
| 9 | 1958 | LCG (ranqd1) | Holon.PRNG | 2.98 | 0.6 | 335.8 | 1343.3 | 1.17x |  |
| 10 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 3.15 | 0.2 | 317.3 | 1269.0 | 1.11x |  |
| 11 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 3.20 | 0.6 | 312.8 | 1251.3 | 1.09x |  |
| 12 | 1991 | Add-with-carry | Holon.PRNG | 3.25 | 1.3 | 307.5 | 1229.9 | 1.07x |  |
| 13 | 2007 | JSF | Holon.PRNG | 3.36 | 0.3 | 298.0 | 1191.8 | 1.04x |  |
| 14 | 1991 | Subtract-with-borrow | Holon.PRNG | 3.47 | 1.5 | 287.9 | 1151.8 | 1.00x |  |
| 15 |  | RTL Random (Integer) | RTL | 3.48 | 0.4 | 287.0 | 1148.0 | 1.00x | Oxygene: the Elements RTL Random class; 31-bit range |
| 16 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 3.49 | 0.2 | 286.3 | 1145.3 | 0.998x | 31-bit output |
| 17 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 3.49 | 0.2 | 286.2 | 1145.0 | 0.997x |  |
| 18 | 2018 | Xoroshiro128+ | Holon.PRNG | 3.50 | 0.4 | 285.7 | 1143.0 | 0.996x |  |
| 19 | 2017 | Middle-Square Weyl | Holon.PRNG | 3.52 | 0.4 | 284.4 | 1137.8 | 0.991x |  |
| 20 | 1993 | KISS | Holon.PRNG | 3.54 | 1.1 | 282.3 | 1129.3 | 0.984x |  |
| 21 | 1991 | MIXMAX (N=17) | Holon.PRNG | 3.86 | 0.4 | 259.0 | 1036.1 | 0.903x |  |
| 22 | 2020 | Squares | Holon.PRNG | 3.89 | 3.0 | 257.3 | 1029.1 | 0.896x |  |
| 23 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 4.09 | 1.7 | 244.5 | 978.2 | 0.852x |  |
| 24 | 1996 | ISAAC-64 | Holon.CSPRNG | 5.08 | 0.3 | 196.7 | 787.0 | 0.686x | cryptographic; refills 256 words at a time |
| 25 | 1996 | ISAAC | Holon.CSPRNG | 5.10 | 0.2 | 195.9 | 783.8 | 0.683x | cryptographic; refills 256 words at a time |
| 26 |  | RTL Random (Float) | RTL | 6.43 | 0.6 | 155.6 | 622.3 | 0.542x | Extended/Double in [0, 1) |
| 27 | 1989 | ACORN (order 10) | Holon.PRNG | 6.88 | 0.7 | 145.3 | 581.3 | 0.506x |  |
| 28 | 1946 | Middle-square (8 digits) | Holon.PRNG | 14.35 | 0.6 | 69.68 | 278.7 | 0.243x | output < 10^8, not full 32-bit |
| 29 | 2016 | RCB | Holon.PRNG | 20.75 | 3.2 | 48.19 | 192.8 | 0.168x |  |
| 30 | 1965 | LFSR | Holon.PRNG | 34.86 | 0.6 | 28.68 | 114.7 | 0.100x | bit generator: 32 steps per Next |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 8808.80 | 1.9 | 0.114 | 0.454 | 0.00040x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2018 | xorshiftr+ | Holon.PRNG | 0.91 | 1.2 | 1103.7 | 8829.3 | 3.85x |  |
| 2 | 2014 | SplitMix | Holon.PRNG | 1.16 | 0.5 | 864.3 | 6914.1 | 3.01x |  |
| 3 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 1.56 | 0.2 | 643.0 | 5144.2 | 2.24x |  |
| 4 | 2018 | Xoroshiro128+ | Holon.PRNG | 1.64 | 0.7 | 611.4 | 4890.9 | 2.13x |  |
| 5 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 2.38 | 0.5 | 420.5 | 3363.7 | 1.47x |  |
| 6 | 1996 | ISAAC-64 | Holon.CSPRNG | 3.53 | 0.3 | 283.7 | 2269.5 | 0.988x | cryptographic; refills 256 words at a time |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 |  | RTL Random (Integer) | RTL | 14.99 | 1.7 | 66.73 | 1.00x | Oxygene: the Elements RTL Random class; 31-bit range |
| 2 |  | Baseline (counter) | Baseline | 23.75 | 1.5 | 42.10 | 0.631x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 3 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 29.50 | 1.2 | 33.90 | 0.508x | 31-bit output |
| 4 | 1994 | Multiply-with-carry | Holon.PRNG | 29.64 | 0.9 | 33.73 | 0.506x |  |
| 5 | 1993 | KISS | Holon.PRNG | 30.04 | 2.3 | 33.29 | 0.499x |  |
| 6 | 1946 | Middle-square (8 digits) | Holon.PRNG | 34.83 | 0.7 | 28.71 | 0.430x | output < 10^8, not full 32-bit |
| 7 | 2014 | SplitMix | Holon.PRNG | 36.49 | 1.8 | 27.41 | 0.411x |  |
| 8 | 2017 | Mulberry32 | Holon.PRNG | 36.80 | 1.9 | 27.17 | 0.407x |  |
| 9 | 2020 | Squares | Holon.PRNG | 37.94 | 2.5 | 26.35 | 0.395x |  |
| 10 | 2018 | Xoroshiro128+ | Holon.PRNG | 38.27 | 6.0 | 26.13 | 0.392x |  |
| 11 | 2018 | xorshiftr+ | Holon.PRNG | 38.59 | 1.5 | 25.91 | 0.388x |  |
| 12 | 2017 | Middle-Square Weyl | Holon.PRNG | 43.69 | 1.4 | 22.89 | 0.343x |  |
| 13 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 45.18 | 3.5 | 22.14 | 0.332x |  |
| 14 | 2016 | RCB | Holon.PRNG | 45.33 | 1.6 | 22.06 | 0.331x |  |
| 15 | 2014 | PCG32 | Holon.PRNG | 46.57 | 4.9 | 21.47 | 0.322x |  |
| 16 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 47.13 | 1.1 | 21.22 | 0.318x |  |
| 17 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 48.12 | 1.0 | 20.78 | 0.311x |  |
| 18 | 1958 | LCG (ranqd1) | Holon.PRNG | 51.07 | 0.6 | 19.58 | 0.293x |  |
| 19 | 1965 | LFSR | Holon.PRNG | 53.82 | 0.7 | 18.58 | 0.278x | bit generator: 32 steps per Next |
| 20 | 1989 | ACORN (order 10) | Holon.PRNG | 82.45 | 1.6 | 12.13 | 0.182x |  |
| 21 | 1991 | Add-with-carry | Holon.PRNG | 83.34 | 3.7 | 12.00 | 0.180x |  |
| 22 | 1991 | Subtract-with-borrow | Holon.PRNG | 88.25 | 4.5 | 11.33 | 0.170x |  |
| 23 | 2007 | JSF | Holon.PRNG | 105.30 | 1.0 | 9.50 | 0.142x |  |
| 24 | 1991 | MIXMAX (N=17) | Holon.PRNG | 125.39 | 3.8 | 7.98 | 0.120x |  |
| 25 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 146.75 | 1.6 | 6.81 | 0.102x |  |
| 26 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 2517.64 | 0.8 | 0.397 | 0.00595x |  |
| 27 | 1996 | ISAAC | Holon.CSPRNG | 2945.57 | 0.4 | 0.339 | 0.00509x | cryptographic; refills 256 words at a time |
| 28 | 1996 | ISAAC-64 | Holon.CSPRNG | 3307.15 | 3.6 | 0.302 | 0.00453x | cryptographic; refills 256 words at a time |
| 29 | 1997 | CMWC (4096) | Holon.PRNG | 7222.04 | 3.2 | 0.138 | 0.00207x |  |
| 30 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 8265.66 | 1.5 | 0.121 | 0.00181x | bit generator; wide M takes the shift-add MulMod path |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
