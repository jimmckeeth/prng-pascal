# PRNG Object Pascal

A collection of **P**seudoRandom **N**umber Generators (PRNG) in Object Pascal for Delphi and Free Pascal.

| ✅    | Generator                                                    | Date                   | First proponents                                             |
| ---- | ------------------------------------------------------------ | ---------------------- | ------------------------------------------------------------ |
|      | [Middle-square method](https://en.wikipedia.org/wiki/Middle-square_method) | 1946                   | [J. von Neumann](https://en.wikipedia.org/wiki/John_von_Neumann) |
|      | [Lehmer generator](https://en.wikipedia.org/wiki/Lehmer_random_number_generator) | 1951                   | [D. H. Lehmer](https://en.wikipedia.org/wiki/D._H._Lehmer)   |
|      | [Linear congruential generator](https://en.wikipedia.org/wiki/Linear_congruential_generator) (LCG) | 1958                   | W. E. Thomson; A. Rotenberg                                  |
|      | [Lagged Fibonacci generator](https://en.wikipedia.org/wiki/Lagged_Fibonacci_generator) (LFG) | 1958                   | G. J. Mitchell and D. P. Moore                               |
|      | [Linear-feedback shift register](https://en.wikipedia.org/wiki/Linear-feedback_shift_register) (LFSR) | 1965                   | R. C. Tausworthe                                             |
|      | [Blum Blum Shub](https://en.wikipedia.org/wiki/Blum_Blum_Shub) | 1986                   | M. Blum, L. Blum and M. Shub                                 |
|      | [ACORN generator](https://en.wikipedia.org/wiki/ACORN_PRNG)  | 1989 (discovered 1984) | R. S. Wikramaratna                                           |
|      | [MIXMAX generator](https://en.wikipedia.org/wiki/MIXMAX_generator) | 1991                   | G. K. Savvidy and N. G. Ter-Arutyunyan-Savvidy               |
|      | Add-with-carry (AWC)                                         | 1991                   | G. Marsaglia and A. Zaman                                    |
|      | Subtract-with-borrow (SWB)                                   | 1991                   | G. Marsaglia and A. Zaman                                    |
|      | [KISS](https://en.wikipedia.org/wiki/KISS_(algorithm))       | 1993                   | G. Marsaglia                                                 |
|      | [Multiply-with-carry](https://en.wikipedia.org/wiki/Multiply-with-carry) (MWC) | 1994                   | G. Marsaglia; C. Koç                                         |
|      | [Mersenne Twister](https://en.wikipedia.org/wiki/Mersenne_Twister) (MT) | 1998                   | M. Matsumoto and T. Nishimura                                |
|      | [Complementary-multiply-with-carry](https://en.wikipedia.org/wiki/Complementary-multiply-with-carry) (CMWC) | 1997                   | R. Couture and P. L’Ecuyer                                   |
|      | [Xorshift](https://en.wikipedia.org/wiki/Xorshift)           | 2003                   | G. Marsaglia                                                 |
|      | [A small noncryptographic PRNG (JSF)](https://burtleburtle.net/bob/rand/smallprng.html) | 2007                   | Bob Jenkins                                                  |
|      | [Mulberry32](https://gist.github.com/tommyettinger/46a874533244883189143505d203312c) | 2017                   | Tommy Ettinger                                               |
|      | [xorshiftr+](https://en.wikipedia.org/wiki/Xorshift#xorshiftr+) | 2018                   | U. C. Çabuk, Ö. Aydın, and G. Dalkılıç                       |
|      | [Xoroshiro128+](https://en.wikipedia.org/wiki/Xoroshiro128+) | 2018                   | D. Blackman, S. Vigna                                        |
|      | [Squares RNG](https://en.wikipedia.org/wiki/Counter-based_random_number_generator#Squares_RNG) | 2020                   | B. Widynski                                                  |

##   Middle-square method

Created in 1946 by [J. von Neumann](https://en.wikipedia.org/wiki/John_von_Neumann), the [Middle-square method](https://en.wikipedia.org/wiki/Middle-square_method) 
