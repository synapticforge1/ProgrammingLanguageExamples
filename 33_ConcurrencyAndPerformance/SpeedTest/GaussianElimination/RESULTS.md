# Results: two ways to solve 500 equations

Times in milliseconds on a Mac with an Apple M6 (macOS 27.3), 2027-01-01: the best of five runs, one language after another
(Grain: two runs, Nu: one). Each program measures itself, so starting up and compiling beforehand are not included.

Every program solves the same 500 equations with 500 unknowns and finds the same answers:

- **Row by row:** the textbook form. It clears one column at a time, so it goes through the rest of the matrix 500 times.
- **Fastest form:** the best one found for the language. Most programs clear eight columns at a time, which goes through the matrix
  only 63 times. Python and Julia call a library.

| Language | Row by row | Fastest form | What the fastest form uses |
| --- | ---: | ---: | --- |
| C | 6.3 | 2.8 | eight columns at a time |
| C++ | 6.3 | 2.7 | eight columns at a time |
| C3 | 6.4 | 3.2 | eight columns at a time |
| C# | 14.6 | 5.1 | eight columns, vectors |
| D | 6.0 | 2.9 | eight columns at a time |
| Dart | 18.7 | 11.5 | eight columns at a time |
| F# | 17.0 | 5.5 | eight columns, vectors |
| Go | 10.0 | 4.2 | eight columns at a time |
| Go (TinyGo) | 10.5 | 5.2 | eight columns at a time |
| Grain | 6558 | 10.0 | eight columns, raw memory |
| Java | 10.6 | 7.7 | eight columns, four rows at a time |
| Julia | 7.1 | 1.0 | the `\` operator (LAPACK) |
| Kotlin | 11.4 | 8.9 | eight columns, four rows at a time |
| Mojo | 52.8 | 3.8 | eight columns, vectors |
| Nu | 14865 | 7647 | eight columns at a time |
| Odin | 6.1 | 3.0 | eight columns at a time |
| Python | 683 | 2.1 | NumPy (LAPACK) |
| Rust | 6.2 | 2.9 | eight columns at a time |
| Swift | 6.3 | 3.0 | eight columns, vectors |
| TypeScript (Bun) | 13.3 | 8.5 | eight columns, four rows at a time |
| TypeScript (Node) | 29.1 | 17.8 | eight columns, four rows at a time |
| V | 6.5 | 3.7 | eight columns at a time |
| Vala | 6.3 | 3.0 | eight columns at a time |
| WebAssembly | 10.5 | 4.0 | eight columns, vectors |
| Zig | 10.3 | 3.0 | eight columns, vectors |

What the numbers show:

- **Both forms do nearly the same calculations.** Eight columns at a time is faster because it loads and stores each number 63 times
  instead of 500 times. That alone makes most compiled languages about twice as fast.
- **The best library wins where there is one.** LAPACK, which Julia includes, needs 1 ms. NumPy makes Python 320 times faster, and
  faster than every program here that does not use a library.
- **A library is not always faster.** In separate tests, Rust's `faer` took 2.8 ms, the same as the program's own form, and `nalgebra`
  7.4 ms. Math.NET took 17.9 ms in C#, more than three times as long as the program's own form.
- **How the numbers are reached matters as much as the method.** Grain's fastest form keeps them in raw memory instead of an array,
  since each array element is a separate object. Mojo's textbook loop uses a `List`; the same loop with a pointer took 11 ms.
- **Java and Kotlin compile while they run.** In a separate test, a warmed-up Java took 5.5 and 3.0 ms, close to C.
