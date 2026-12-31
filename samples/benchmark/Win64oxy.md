# PRNG benchmark

- Oxygene (Elements Island, ebuild), x86_64-windows (64-bit), optimization on
- CPU: AMD64 Family 23 Model 113 Stepping 0, AuthenticAMD
- 9 samples x ~250 ms each, seed 12345, kinds next32,next64,init

## Next (32-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 |  | Baseline (counter) | Baseline | 2.19 | 13.8 | 457.0 | 1827.8 | 1.91x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 2 | 2014 | SplitMix | Holon.PRNG | 2.51 | 16.2 | 398.7 | 1594.7 | 1.66x |  |
| 3 | 2017 | Mulberry32 | Holon.PRNG | 2.83 | 11.2 | 353.6 | 1414.4 | 1.48x |  |
| 4 | 2018 | xorshiftr+ | Holon.PRNG | 2.98 | 6.6 | 335.8 | 1343.0 | 1.40x |  |
| 5 | 1994 | Multiply-with-carry | Holon.PRNG | 3.01 | 14.4 | 332.0 | 1328.0 | 1.39x |  |
| 6 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 3.05 | 7.5 | 327.8 | 1311.0 | 1.37x |  |
| 7 | 1997 | CMWC (4096) | Holon.PRNG | 3.25 | 8.0 | 307.4 | 1229.7 | 1.28x |  |
| 8 | 2014 | PCG32 | Holon.PRNG | 3.29 | 11.2 | 304.0 | 1215.8 | 1.27x |  |
| 9 | 1958 | LCG (ranqd1) | Holon.PRNG | 3.45 | 6.1 | 289.6 | 1158.3 | 1.21x |  |
| 10 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 3.46 | 16.6 | 288.7 | 1154.8 | 1.20x |  |
| 11 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 3.72 | 9.7 | 269.0 | 1075.9 | 1.12x |  |
| 12 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 3.73 | 9.6 | 268.3 | 1073.1 | 1.12x |  |
| 13 | 2017 | Middle-Square Weyl | Holon.PRNG | 3.92 | 10.2 | 255.4 | 1021.4 | 1.07x |  |
| 14 | 1991 | Add-with-carry | Holon.PRNG | 4.06 | 9.4 | 246.5 | 986.1 | 1.03x |  |
| 15 | 1993 | KISS | Holon.PRNG | 4.11 | 11.6 | 243.4 | 973.8 | 1.02x |  |
| 16 | 1991 | Subtract-with-borrow | Holon.PRNG | 4.12 | 14.4 | 242.5 | 970.1 | 1.01x |  |
| 17 |  | RTL Random (Integer) | RTL | 4.17 | 13.3 | 239.7 | 958.7 | 1.00x | Oxygene: the Elements RTL Random class; 31-bit range |
| 18 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 4.23 | 11.2 | 236.6 | 946.5 | 0.987x | 31-bit output |
| 19 | 2018 | Xoroshiro128+ | Holon.PRNG | 4.36 | 13.4 | 229.4 | 917.6 | 0.957x |  |
| 20 | 2020 | Squares | Holon.PRNG | 4.43 | 12.7 | 225.9 | 903.5 | 0.942x |  |
| 21 | 1991 | MIXMAX (N=17) | Holon.PRNG | 4.48 | 8.5 | 223.4 | 893.6 | 0.932x |  |
| 22 | 2007 | JSF | Holon.PRNG | 4.99 | 20.8 | 200.4 | 801.5 | 0.836x |  |
| 23 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 5.19 | 14.1 | 192.7 | 771.0 | 0.804x |  |
| 24 | 1996 | ISAAC-64 | Holon.CSPRNG | 5.20 | 7.7 | 192.5 | 770.0 | 0.803x | cryptographic; refills 256 words at a time |
| 25 | 1996 | ISAAC | Holon.CSPRNG | 6.16 | 12.1 | 162.4 | 649.7 | 0.678x | cryptographic; refills 256 words at a time |
| 26 |  | RTL Random (Float) | RTL | 7.62 | 8.8 | 131.3 | 525.1 | 0.548x | Extended/Double in [0, 1) |
| 27 | 1989 | ACORN (order 10) | Holon.PRNG | 9.84 | 10.4 | 101.6 | 406.5 | 0.424x |  |
| 28 | 2016 | RCB | Holon.PRNG | 16.27 | 9.3 | 61.44 | 245.8 | 0.256x |  |
| 29 | 1946 | Middle-square (8 digits) | Holon.PRNG | 16.67 | 9.4 | 59.98 | 239.9 | 0.250x | output < 10^8, not full 32-bit |
| 30 | 1965 | LFSR | Holon.PRNG | 38.04 | 17.2 | 26.29 | 105.1 | 0.110x | bit generator: 32 steps per Next |
| 31 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 10592.48 | 12.9 | 0.094 | 0.378 | 0.00039x | bit generator; wide M takes the shift-add MulMod path |

## Next64 (64-bit)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | MB/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|--:|---|
| 1 | 2018 | xorshiftr+ | Holon.PRNG | 1.04 | 8.7 | 962.2 | 7697.7 | 4.01x |  |
| 2 | 2014 | SplitMix | Holon.PRNG | 1.43 | 13.3 | 696.9 | 5575.4 | 2.91x |  |
| 3 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 1.77 | 9.5 | 563.7 | 4509.4 | 2.35x |  |
| 4 | 2018 | Xoroshiro128+ | Holon.PRNG | 2.01 | 12.3 | 498.5 | 3987.6 | 2.08x |  |
| 5 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 2.79 | 9.3 | 358.4 | 2867.0 | 1.50x |  |
| 6 | 1996 | ISAAC-64 | Holon.CSPRNG | 3.78 | 6.4 | 264.8 | 2118.1 | 1.10x | cryptographic; refills 256 words at a time |

## Init (create+seed+draw+free)

| # | Year | Generator | Group | ns/op | +/-% | M ops/s | vs RTL | Note |
|--:|--:|---|---|--:|--:|--:|--:|---|
| 1 |  | RTL Random (Integer) | RTL | 57.44 | 7.7 | 17.41 | 1.00x | Oxygene: the Elements RTL Random class; 31-bit range |
| 2 |  | Baseline (counter) | Baseline | 133.76 | 16.9 | 7.48 | 0.429x | harness loop + one virtual call; the floor under every TCustomPRNG figure |
| 3 | 1993 | KISS | Holon.PRNG | 176.01 | 7.8 | 5.68 | 0.326x |  |
| 4 | 1965 | LFSR | Holon.PRNG | 182.65 | 11.0 | 5.47 | 0.314x | bit generator: 32 steps per Next |
| 5 | 1951 | Lehmer (MINSTD 16807) | Holon.PRNG | 185.04 | 7.3 | 5.40 | 0.310x | 31-bit output |
| 6 | 2018 | xorshiftr+ | Holon.PRNG | 188.00 | 11.6 | 5.32 | 0.306x |  |
| 7 | 2017 | Mulberry32 | Holon.PRNG | 191.33 | 12.1 | 5.23 | 0.300x |  |
| 8 | 2014 | SplitMix | Holon.PRNG | 194.02 | 10.4 | 5.15 | 0.296x |  |
| 9 | 1994 | Multiply-with-carry | Holon.PRNG | 196.42 | 11.2 | 5.09 | 0.292x |  |
| 10 | 1946 | Middle-square (8 digits) | Holon.PRNG | 200.43 | 11.2 | 4.99 | 0.287x | output < 10^8, not full 32-bit |
| 11 | 2016 | RCB | Holon.PRNG | 208.15 | 6.9 | 4.80 | 0.276x |  |
| 12 | 2020 | Squares | Holon.PRNG | 208.80 | 19.5 | 4.79 | 0.275x |  |
| 13 | 2018 | Xoroshiro128+ | Holon.PRNG | 218.09 | 11.3 | 4.59 | 0.263x |  |
| 14 | 2017 | Middle-Square Weyl | Holon.PRNG | 245.45 | 10.9 | 4.07 | 0.234x |  |
| 15 | 2023 | Collatz-Weyl (CWG64) | Holon.PRNG | 249.80 | 9.5 | 4.00 | 0.230x |  |
| 16 | 2021 | LXM (L64X128Mix) | Holon.PRNG | 250.98 | 9.4 | 3.98 | 0.229x |  |
| 17 | 2014 | PCG32 | Holon.PRNG | 258.16 | 17.1 | 3.87 | 0.222x |  |
| 18 | 2007 | JSF | Holon.PRNG | 274.69 | 9.9 | 3.64 | 0.209x |  |
| 19 | 2003 | Xorshift (xorshift32) | Holon.PRNG | 277.06 | 13.7 | 3.61 | 0.207x |  |
| 20 | 1958 | LCG (ranqd1) | Holon.PRNG | 325.25 | 10.4 | 3.07 | 0.177x |  |
| 21 | 1991 | Add-with-carry | Holon.PRNG | 480.38 | 6.1 | 2.08 | 0.120x |  |
| 22 | 1989 | ACORN (order 10) | Holon.PRNG | 481.54 | 15.0 | 2.08 | 0.119x |  |
| 23 | 1991 | Subtract-with-borrow | Holon.PRNG | 487.37 | 11.2 | 2.05 | 0.118x |  |
| 24 | 1991 | MIXMAX (N=17) | Holon.PRNG | 584.09 | 9.4 | 1.71 | 0.098x |  |
| 25 | 1958 | Lagged Fibonacci (55,24) | Holon.PRNG | 862.62 | 7.3 | 1.16 | 0.067x |  |
| 26 | 1998 | Mersenne Twister (MT19937) | Holon.PRNG | 10133.06 | 12.6 | 0.099 | 0.00567x |  |
| 27 | 1986 | Blum Blum Shub (64-bit M) | Holon.PRNG | 10217.16 | 15.6 | 0.098 | 0.00562x | bit generator; wide M takes the shift-add MulMod path |
| 28 | 1996 | ISAAC | Holon.CSPRNG | 10987.93 | 11.8 | 0.091 | 0.00523x | cryptographic; refills 256 words at a time |
| 29 | 1996 | ISAAC-64 | Holon.CSPRNG | 13184.42 | 13.1 | 0.076 | 0.00436x | cryptographic; refills 256 words at a time |
| 30 | 1997 | CMWC (4096) | Holon.PRNG | 33147.83 | 11.8 | 0.030 | 0.00173x |  |

*ns/op* is the median of the samples; *+/-%* is their relative standard deviation. *vs RTL* is how many times faster than the RTL `Random(MaxInt)` a call is (>1 is faster). *Baseline (counter)* only increments, so its figure is the harness overhead under every Holon.PRNG entry.
