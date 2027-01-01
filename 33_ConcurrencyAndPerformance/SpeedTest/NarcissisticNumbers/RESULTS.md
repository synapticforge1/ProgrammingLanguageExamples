# Results: four ways to find narcissistic numbers

Times in milliseconds on a Mac with an Apple M6 (macOS 27.3), 2026-12-31: the best of three runs, one language after another
(Nu: one run). Each program measures itself, so starting up and compiling beforehand are not included.

- **By division:** tests every number up to 6 digits and takes the digits off with division.
- **By text:** tests every number up to 6 digits and reads the digits from its text.
- **Combinations:** tries each combination of digits once, up to 6 digits and up to 15 digits.
- **Still fit:** the same, but drops a group of combinations as soon as the first digits of their sums are known and do not fit.
  Up to 15 digits and up to 60 digits, measured 2027-01-01.

| Language | By division, 6 | By text, 6 | Combinations, 6 | Combinations, 15 | Still fit, 15 | Still fit, 60 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| C | 1.5 | 27.1 | 0.018 | 9.3 | 1.7 | 312 |
| C++ | 1.5 | 9.2 | 0.016 | 7.1 | 1.8 | 320 |
| C3 | 1.7 | 23.2 | 0.012 | 7.1 | 1.8 | 327 |
| C# | 3.5 | 14.3 | 0.778 | 12.7 | 10.5 | 540 |
| D | 1.7 | 17.5 | 0.031 | 7.8 | 1.8 | 338 |
| Dart | 7.7 | 28.5 | 1.047 | 21.9 | 7.2 | 662 |
| F# | 3.8 | 62.4 | 0.748 | 14.2 | 12.4 | 661 |
| Go | 2.2 | 18.5 | 0.023 | 11.2 | 2.3 | 381 |
| Go (TinyGo) | 2.5 | 22.2 | 0.034 | 12.0 | 1.8 | 339 |
| Grain | 1882.8 | 5836.9 | 0.272 | 27.3 | 5.2 | 532 |
| Java | 8.1 | 21.6 | 0.571 | 14.9 | 5.9 | 436 |
| Julia | 3.1 | 36.0 | 0.050 | 12.8 | 2.0 | 354 |
| Kotlin | 6.2 | 17.0 | 3.730 | 12.9 | 7.7 | 489 |
| Mojo | 3.3 | 12.5 | 0.031 | 6.9 | 2.8 | 510 |
| Nu | 2705.7 | 4109.2 | 28.175 | 9422.1 | 414.4 | 43799 |
| Odin | 1.7 | 10.2 | 0.018 | 8.1 | 2.0 | 331 |
| Python | 166.0 | 257.1 | 1.508 | 867.5 | 31.9 | 6247 |
| Rust | 1.5 | 19.4 | 0.014 | 8.9 | 1.8 | 312 |
| Swift | 2.0 | 18.8 | 0.055 | 13.7 | 3.3 | 555 |
| TypeScript (Bun) | 7.9 | 32.5 | 0.739 | 33.7 | 5.8 | 711 |
| TypeScript (Node) | 7.0 | 40.9 | 0.926 | 41.3 | 8.0 | 760 |
| V | 6.8 | 15.6 | 0.029 | 7.4 | 2.2 | 381 |
| V, built without `-prod` | 20.8 | 47.5 | 0.135 | 41.4 | 6.3 | 1080 |
| Vala | 1.7 | 39.6 | 0.038 | 8.5 | 1.9 | 332 |
| Vala, built without `-X -O2` | 7.9 | 80.8 | 0.094 | 24.7 | 7.7 | 1294 |
| WebAssembly | 2.6 | 15.8 | 0.048 | 11.0 | 2.3 | 426 |
| Zig | 1.7 | 10.9 | 0.017 | 7.0 | 1.9 | 332 |

What the numbers show:

- There are exactly 89 narcissistic numbers, 0 included, and every program finds them all. The largest has 39 digits. The search goes
  on to 60 digits, which proves that there are no more: a sum of 61 nines, each to the power 61, has only 60 digits.
- Dropping what cannot fit saves nearly all of the work. Up to 15 digits, Python went from 868 ms to 32 ms. Up to 60 digits there
  are about 400 billion combinations, and the search looks at 13 million of them.
- The better search beats every tuned loop. Python needs 1.5 ms for the numbers up to 6 digits; C, testing every number by
  division, needs the same 1.5 ms.
- The best form depends on the language. Most programs pack the digit counts into one 64-bit integer and compare them at once.
  In Python and Nu that was no faster, so they keep a simpler form.
- Nu spreads the two searches up to 15 digits and the one up to 60 over all processor cores; the other programs use one core.
- V and Vala build without optimization unless told to. The plain rows are with it, as `scripts/verify.ts` builds speed tests.
- The times below about 0.1 ms are too short to compare languages with.
