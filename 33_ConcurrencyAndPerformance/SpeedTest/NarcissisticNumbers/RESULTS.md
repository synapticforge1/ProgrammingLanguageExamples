# Results: three ways to find narcissistic numbers

Times in milliseconds on a Mac with an Apple M6 (macOS 27.3), 2026-12-31: the best of three runs, one language after another
(Nu: one run). Each program measures itself, so starting up and compiling beforehand are not included.

- **By division:** tests every number up to 6 digits and takes the digits off with division.
- **By text:** tests every number up to 6 digits and reads the digits from its text.
- **Combinations:** tries each combination of digits once, up to 6 digits and up to 15 digits.

| Language | By division, 6 | By text, 6 | Combinations, 6 | Combinations, 15 |
| --- | ---: | ---: | ---: | ---: |
| C | 1.5 | 27.1 | 0.018 | 9.3 |
| C++ | 1.5 | 9.2 | 0.016 | 7.1 |
| C3 | 1.7 | 23.2 | 0.012 | 7.1 |
| C# | 3.5 | 14.3 | 0.778 | 12.7 |
| D | 1.7 | 17.5 | 0.031 | 7.8 |
| Dart | 7.7 | 28.5 | 1.047 | 21.9 |
| F# | 3.8 | 62.4 | 0.748 | 14.2 |
| Go | 2.2 | 18.5 | 0.023 | 11.2 |
| Go (TinyGo) | 2.5 | 22.2 | 0.034 | 12.0 |
| Grain | 1882.8 | 5836.9 | 0.272 | 27.3 |
| Java | 8.1 | 21.6 | 0.571 | 14.9 |
| Julia | 3.1 | 36.0 | 0.050 | 12.8 |
| Kotlin | 6.2 | 17.0 | 3.730 | 12.9 |
| Mojo | 3.3 | 12.5 | 0.031 | 6.9 |
| Nu | 2705.7 | 4109.2 | 28.175 | 17336.1 |
| Odin | 1.7 | 10.2 | 0.018 | 8.1 |
| Python | 166.0 | 257.1 | 1.508 | 867.5 |
| Rust | 1.5 | 19.4 | 0.014 | 8.9 |
| Swift | 2.0 | 18.8 | 0.055 | 13.7 |
| TypeScript (Bun) | 7.9 | 32.5 | 0.739 | 33.7 |
| TypeScript (Node) | 7.0 | 40.9 | 0.926 | 41.3 |
| V | 6.8 | 15.6 | 0.029 | 7.4 |
| V, built without `-prod` | 20.8 | 47.5 | 0.135 | 41.4 |
| Vala | 1.7 | 39.6 | 0.038 | 8.5 |
| Vala, built without `-X -O2` | 7.9 | 80.8 | 0.094 | 24.7 |
| WebAssembly | 2.6 | 15.8 | 0.048 | 11.0 |
| Zig | 1.7 | 10.9 | 0.017 | 7.0 |

What the numbers show:

- The better search beats every tuned loop. Python needs 1.5 ms for the numbers up to 6 digits; C, testing every number by
  division, needs the same 1.5 ms.
- The best form depends on the language. Most programs pack the digit counts into one 64-bit integer and compare them at once.
  In Python and Nu that was no faster, so they keep a simpler form.
- V and Vala build without optimization unless told to. The plain rows are with it, as `scripts/verify.ts` builds speed tests.
- The times below about 0.1 ms are too short to compare languages with.
