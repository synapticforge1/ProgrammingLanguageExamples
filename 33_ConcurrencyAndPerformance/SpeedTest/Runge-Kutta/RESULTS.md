# Results: five ways to run Runge-Kutta

Times in milliseconds on a Mac with an Apple M6 (macOS 27.3), 2027-01-01: the best of five runs, one language after another
(Nu: one run). Each program measures itself, so starting up and compiling beforehand are not included.

Every program solves y' = t * sqrt(y) from t = 0 to 10.

One start value, y(0) = 1:

- **General:** the textbook form of the fourth-order method (RK4), 1,000,000 steps. It takes any slope function and keeps every point.
- **Written out:** the same method and steps, with the slope written into the loop and only the last point kept.
- **Extrapolation:** another method with 10 large steps. It crosses each one 7 times, more finely every time, and cancels the errors.

1000 start values, 1000 steps each, so again 1,000,000 steps in all:

- **One by one:** finishes one start value before it begins the next.
- **Side by side:** takes all start values one step further, then does the next step.

| Language | General | Written out | Extrapolation | One by one | Side by side |
| --- | ---: | ---: | ---: | ---: | ---: |
| C | 21.7 | 18.2 | 0.001 | 17.9 | 0.9 |
| C++ | 23.7 | 18.3 | 0.001 | 18.1 | 0.9 |
| C3 | 21.8 | 18.0 | 0.001 | 17.8 | 0.9 |
| C# | 29.1 | 18.2 | 0.110 | 18.2 | 1.7 |
| D | 22.2 | 18.5 | 0.001 | 18.2 | 0.9 |
| Dart | 36.2 | 20.0 | 0.106 | 18.3 | 2.2 |
| F# | 35.3 | 18.2 | 0.105 | 18.1 | 1.6 |
| Go | 21.2 | 18.1 | 0.002 | 17.9 | 1.8 |
| Go (TinyGo) | 21.7 | 18.0 | 0.001 | 17.8 | 1.8 |
| Grain | 906.6 | 18.3 | 0.290 | 18.1 | 1.8 |
| Java | 25.5 | 19.3 | 0.120 | 18.2 | 4.6 |
| Julia | 26.9 | 18.0 | 0.003 | 17.8 | 0.9 |
| Kotlin | 25.7 | 19.0 | 0.023 | 18.0 | 4.6 |
| Mojo | 21.8 | 18.0 | 0.001 | 18.0 | 0.9 |
| Nu | 3846.3 | 1319.3 | 0.895 | 1384.4 | 1160.8 |
| Odin | 22.9 | 18.6 | 0.001 | 18.3 | 0.9 |
| Python (side by side with NumPy) | 197.4 | 111.9 | 0.052 | 113.0 | 5.7 |
| Rust | 21.8 | 18.1 | 0.001 | 17.9 | 0.9 |
| Swift | 22.2 | 18.1 | 0.002 | 17.9 | 0.9 |
| TypeScript (Bun) | 22.4 | 20.7 | 0.095 | 24.5 | 2.1 |
| TypeScript (Node) | 24.9 | 19.5 | 0.118 | 18.5 | 3.0 |
| V | 21.7 | 18.1 | 0.001 | 17.9 | 0.9 |
| Vala | 22.0 | 18.1 | 0.001 | 17.9 | 0.9 |
| WebAssembly | 26.4 | 19.5 | 0.002 | 19.3 | 0.9 |
| Zig | 21.8 | 18.1 | 0.001 | 17.8 | 0.9 |

What the numbers show:

- **Tuning the loop changes little in compiled languages.** They all need about 18 ms, because each square root waits for the one
  before it. It helps more where calls and boxed numbers cost much: Python and Nu 2 to 3 times, and Grain 50 times, because there the loop also works on raw floats.
- **Changing the order of the work gives up to 20 times more.** Side by side does the same calculations with the same results, but
  the values do not wait for each other, so the processor works on many at once.
- **How to get there depends on the language.** C, C++, C3, D, Odin, Rust, Swift, V, Vala, Java and Kotlin turn the plain loop into
  vector instructions. Zig, Mojo, C#, F# and WebAssembly name the vectors in the code. Julia needs a square root without a check.
  Go, TinyGo, Dart, Grain and TypeScript use no vectors and still gain 6 to 12 times.
- **In Python the order matters because of NumPy,** which works on all values in one call, in compiled code. The same order in
  plain Python takes 91.4 ms, hardly less than one by one.
- **In Nu the order hardly matters,** because running the program itself takes most of the time.
- **Changing the method wins by far.** Extrapolation calls the slope 570 times instead of 4,000,000 times and ends slightly closer to
  the exact answer: 133 units in the last place instead of 171. Python needs 0.05 ms for it, C 18 ms for the million steps.
- Java and Kotlin compile while they run: in a separate test, Java's first side-by-side run took 4.5 ms and its second 0.9 ms.
- Extrapolation takes too little time to compare languages with.
