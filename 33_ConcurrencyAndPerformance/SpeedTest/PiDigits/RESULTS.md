# Results: three ways to calculate the digits of pi

Times in milliseconds on a Mac with an Apple M6 (macOS 27.3), 2027-01-01: the best of five runs, one language after another
(Grain and Nu: two runs). Each program measures itself, so starting up and compiling beforehand are not included.

- **One digit at a time:** the spigot of Rabinowitz and Wagon. It brings out the digits one after another and needs only ordinary whole
  numbers. For 1000 digits it goes over some 3400 numbers 1010 times.
- **Nine digits at a time:** the same method, tuned. Each pass brings out nine digits, and every pass is shorter than the one before.
- **All at once:** another method, the series of the Chudnovsky brothers. Every term gives 14 more digits. The terms are added as
  fractions, in halves, so that the work is a few multiplications of very large numbers.

| Language | One digit, 1000 | Nine digits, 1000 | All at once, 1000 | All at once, 10,000 | Large numbers |
| --- | ---: | ---: | ---: | ---: | --- |
| C | 8.4 | 0.53 | 0.04 | 0.40 | GMP |
| C++ | 8.4 | 0.53 | 0.04 | 0.44 | GMP |
| C3 | 8.5 | 0.52 | 0.03 | 0.36 | GMP |
| C# | 9.1 | 1.12 | 1.43 | 0.40 | GMP |
| D | 8.4 | 0.53 | 0.03 | 0.36 | GMP |
| Dart | 12.6 | 1.44 | 3.21 | 0.57 | GMP |
| F# | 11.0 | 0.53 | 2.30 | 0.40 | GMP |
| Go | 8.4 | 0.54 | 0.06 | 0.59 | GMP |
| Go (TinyGo) | 8.2 | 0.53 | 0.03 | 0.37 | GMP |
| Grain | 1859 | 0.69 | 0.31 | 7.7 | written out, 32-bit words |
| Java | 9.7 | 1.90 | 1.56 | 14.5 | `BigInteger` |
| Julia | 11.6 | 0.53 | 0.05 | 0.39 | `BigInt`, which is GMP |
| Kotlin | 16.3 | 1.74 | 1.34 | 11.8 | `BigInteger` |
| Mojo | 8.3 | 0.54 | 0.34 | 0.63 | GMP |
| Nu | 3540 | 205 | 53.9 | 2739 | written out, words of seven digits |
| Odin | 8.3 | 0.54 | 0.03 | 0.36 | GMP |
| Python | 167 | 14.3 | 0.08 | 0.53 | GMP (`gmpy2`) |
| Rust | 8.5 | 0.53 | 0.03 | 0.36 | GMP |
| Swift | 8.5 | 0.55 | 0.03 | 0.37 | GMP |
| TypeScript (Bun) | 10.1 | 1.79 | 0.12 | 0.82 | `BigInt` |
| TypeScript (Node) | 12.2 | 1.96 | 0.12 | 1.15 | `BigInt` |
| V | 8.5 | 0.53 | 0.03 | 0.35 | GMP |
| Vala | 8.5 | 0.53 | 0.03 | 0.36 | GMP |
| WebAssembly | 9.6 | 0.53 | 0.03 | 1.75 | written out, 64-bit words |
| Zig | 8.4 | 0.54 | 0.04 | 0.40 | GMP |

What the numbers show:

- **Tuning makes it 16 times as fast, the better method more than 200 times.** That is for C and 1000 digits. The gap grows with the number of digits:
  the spigot's work grows with the square of it. In C, nine digits at a time took 52 ms for 10,000 digits, all at once 0.4 ms.
- **The method matters more than the language.** Python with the third method is 100 times faster than C with the first.
- **GMP makes most languages equally fast.** Their own large numbers took longer for 10,000 digits in separate tests: Go 2.7 ms, C#
  4 to 5, D 7 to 11 and Dart 6 to 9. Written out simply in C, without GMP, it took 1.4 ms.
- **A library has a price at the start.** C#, F#, Dart and Mojo look up GMP's functions while they run, which is most of their time for
  1000 digits. In Java that took 20 ms, more than both calculations with its own `BigInteger`, so Java and Kotlin use that. Once the
  functions were found, GMP needed 2.4 ms for 10,000 digits.
- **Large numbers written by hand can beat the built-in ones.** Grain's own `BigInt` took 250 ms for 10,000 digits. The same calculation
  on raw memory takes 7.7.
- **Java and Kotlin compile while they run:** in a separate test, `BigInteger` went from 8 to about 2.5 ms when the calculation was
  repeated.
- Grain and Nu are slow at the first form because every step costs much there: Grain's `/` and `%` work for all kinds of numbers, and Nu
  interprets each step.

To run these programs, GMP must be installed: `brew install gmp pkgconf` on macOS, `apt install libgmp-dev pkg-config` on Ubuntu.
Java, Kotlin, TypeScript, Grain, Nu and WebAssembly do not need it, and Julia and Python bring their own.
