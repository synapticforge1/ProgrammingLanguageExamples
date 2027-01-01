# Known issues and quirks

Things that behave differently from what a reader may expect, found while running these examples on several systems. Each
one is also marked in the code, in a comment that starts with `Note (<system, CPU or version>)`; to list them all:
`git grep -n "Note ("`.

Versions are the ones the quirk was seen with. "By design" means the language or system works that way; "bug" means the
result is wrong. Systems tested so far: Windows on x64 (with Linux under WSL) and macOS on ARM. RISC-V is planned.

## Systems and CPUs

| What happens | What the examples do | Example |
| --- | --- | --- |
| **ARM and RISC-V: integer division by zero does not trap.** x64 raises an error; ARM gives 0 and RISC-V gives -1. | C and C++ raise the signal themselves on those CPUs | [DetectDivisionByZero](01_Mathematics/FloatingPointAndAccuracy/DetectDivisionByZero) |
| **ARM: `a * b + c` may be rounded once instead of twice** (fused multiply-add), which changes the last digits. By design. Seen in C, C++, Go, Mojo, V and Vala; other CPUs with this instruction, such as RISC-V, can do the same. | C and C++: `#pragma STDC FP_CONTRACT OFF`. Go: `float64(a * b)` forces the rounding. Mojo: `--fp-mode contract=off`. V: `v -cflags -ffp-contract=off`. Vala: `valac -X -ffp-contract=off` | [GaussianElimination](01_Mathematics/LinearAlgebra/GaussianElimination), [DeterminantAndPermanent](01_Mathematics/LinearAlgebra/DeterminantAndPermanent) |
| **A C `long` is 4 bytes on Windows and 8 on macOS and 64-bit Linux;** Python's `array('l')` follows it, and `array('u')` takes 2 bytes per character on Windows and 4 elsewhere. By design. | Expected outputs per system | [VariableSize_Get](30_ProgrammingLanguageComponents/VariableSize_Get) |
| **Plain `char` in C and C++ is unsigned on ARM and RISC-V Linux,** so it cannot hold -1, and a loop that stores `fgetc` in a `char` never sees `EOF`. On x64, Windows and macOS it is signed. By design. | `signed char`, or `int` for `fgetc` | [Soundex](22_EncodingAndCompression/Soundex) |
| **macOS has no `libm.so.6`.** A program that loads the math library by its Linux name crashes. | Vala: fall back to `dlopen (null, 2)`, or call GLib's `Math` | [RootsOfUnity](01_Mathematics/General/RootsOfUnity) |
| **macOS: clang rejects `"\u0004"`** in the C code that Vala generates. | Write `"\x04"` | [SynchronousConcurrency](33_ConcurrencyAndPerformance/SynchronousConcurrency) |
| **Antivirus programs may block or report some examples by mistake.** They do harmless work that malware does too: running machine code from memory, and trying many hashes on all CPU cores. Not seen so far. | Nothing. If an example is blocked, leave the protection on and skip that example | [MachineCode](32_OSSystemAndInterop/MachineCode), [miniMiner](21_HashingChecksumsAndValidation/miniMiner), [ParallelBruteForce](21_HashingChecksumsAndValidation/ParallelBruteForce) |
| **A Mac opens windows only on the program's first thread.** Java, Kotlin and Dart start `main` on another thread; other languages use the first. By design. | Java and Kotlin: run with `java -XstartOnFirstThread`. Go: `runtime.LockOSThread()` in `init`. Dart never runs on the first thread, so its window is in a small helper program | [_WindowCreation](06_UserInterface/GUIandGraphics/_WindowCreation) |

## All languages with 64-bit floats

| What happens | What the examples do | Example |
| --- | --- | --- |
| **Two formulas for the same value rarely agree to the last bit,** so `==` between them fails. | Compare within a small tolerance | [CumulativeStandardDeviation](01_Mathematics/Statistics/CumulativeStandardDeviation) |
| **Waiting until two steps are exactly equal may never end:** Newton's method can jump between two neighbouring values forever. | Stop when the step is small enough | [Gauss-Legendre quadrature](01_Mathematics/NumericalMethods/NumericalIntegration-Gauss-LegendreQuadrature) |
| **Digits after about the 17th are not digits of the answer,** only the exact value of the stored float. | Say so in the file header | [NthRoot](01_Mathematics/NumericalMethods/NthRoot) |
| **Some formatters fill up with zeros** instead of printing the exact value: 0.1 with 30 decimals. Java, Kotlin, V 0.5.3, Zig 0.17. | Java and Kotlin: `BigDecimal`. V and Zig: work out the digits | [NthRoot](01_Mathematics/NumericalMethods/NthRoot) |
| **Exponents have different widths:** `2.462e-8` in Rust, Dart, Zig and TypeScript, `2.462e-08` in C and Python, `2.462e-008` in .NET. By design. | Add or remove the zero | [LogisticCurveFitting](01_Mathematics/Statistics/LogisticCurveFittingInEpidemiology) |
| **Default printing hides digits in some languages:** 1/9 shows as `0.111111` in C (`%g`), C++, D and C3; most others show every digit needed. By design. | Left as it is, to show the difference | [AccuracyTests](01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/RESULTS.md) |
| **2.5 rounds to 3 in some languages and to 2 in others.** Python, Julia, Mojo, .NET, Grain and Kotlin's `round` go to the even neighbour; C, Go, Swift and others go away from zero; Java and TypeScript go up. By design. | Left as it is, to show the difference | [AccuracyTests](01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/RESULTS.md) |
| **Go, Zig, Odin and Mojo calculate `0.1 + 0.2` written with literals more exactly** and print 0.3; with variables they print 0.30000000000000004. By design. | Typed variables | [AccuracyTests](01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/RESULTS.md) |

## By language

### C

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`-std=c17` hides `M_PI`** on Linux and Windows; macOS keeps it. By design. | Define the constant | [ChebyshevCoefficients](01_Mathematics/NumericalMethods/ChebyshevCoefficients) |
| **On Linux, `-std=c17` also hides POSIX functions** such as `strdup`, `usleep` and `popen`. macOS shows them. By design. | `#define _DEFAULT_SOURCE` before the first `#include` | [Anagrams](12_TextProcessingAndWordGames/Anagrams) |
| **The name of a UTF-8 locale differs by system:** `.UTF-8` on Windows; `C.UTF-8` or `en_US.UTF-8` elsewhere. | Try the known names | [ReadAFileCharacterByCharacter_UTF8](03_FilesAndDataFormats/ReadAFileCharacterByCharacter_UTF8) |
| **macOS: `fopen` mode `"wx+"` opens for writing only.** The standard spelling `"w+x"` also reads. | `"w+x"` | [_SecureTemporaryFile](03_FilesAndDataFormats/_SecureTemporaryFile) (in C3) |
| **`lfind` takes the length as `unsigned int *` on Windows** and as `size_t *` elsewhere. By design. | A type chosen per system | [SearchAListOfRecords](10_SortingAndSearching/SearchAListOfRecords) |

### C++

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`std::normal_distribution` gives other numbers in each standard library,** even with the same seed: the standard does not fix the method. By design. | Make the values with Box-Muller | [Statistics-NormalDistribution](01_Mathematics/Statistics/Statistics-NormalDistribution) |
| **Zig 0.17 on macOS: `FLT_MAX` is missing when `<iostream>` comes before `<cfloat>`,** and the other order breaks `<complex>`. | `std::numeric_limits` | [VariableSize_Set](30_ProgrammingLanguageComponents/VariableSize_Set) |

### C# and F#, Java and Kotlin

| What happens | What the examples do | Example |
| --- | --- | --- |
| **C#: `System.Drawing.Bitmap` works on Windows only.** By design. | A small image class | [BilinearInterpolation](01_Mathematics/NumericalMethods/BilinearInterpolation) |
| **Number formats follow the system's language:** 0.5 prints as `0,50` on a German system. By design. | Java and Kotlin: `Locale.ROOT`. .NET: the invariant culture | [ChebyshevCoefficients](01_Mathematics/NumericalMethods/ChebyshevCoefficients) |
| **Java and Kotlin: `%.10g` keeps trailing zeros,** unlike C. By design. | `BigDecimal` rounds and strips them | [Gauss-Legendre quadrature](01_Mathematics/NumericalMethods/NumericalIntegration-Gauss-LegendreQuadrature) |
| **C# and F#: the `E` format writes three exponent digits,** `e-007`. By design. | Remove the extra zero, or use a custom format | [Runge-KuttaMethod](01_Mathematics/NumericalMethods/Runge-KuttaMethod) |
| **F#: `%A`, `%g` and `%f` hide digits:** 1/9 gives `0.1111111111` or `0.111111`. By design. | `Console.WriteLine` | [AccuracyTests](01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/RESULTS.md) |
| **Kotlin: `round(2.5)` is 2.0, but `2.5.roundToLong()` is 3.** By design. | Named in the code | [AccuracyTests](01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/RESULTS.md) |
| **Java: `getAverage()` of no values is 0.0,** not NaN. By design. | Test `getCount()` first | [MergeAndAggregateDatasets](01_Mathematics/Statistics/MergeAndAggregateDatasets) |
| **C#: a single-file program is built without optimization** (.NET 10), about 3 times slower in number loops. By design. | `#:property Optimize=true` at the top | [NarcissisticNumbers](33_ConcurrencyAndPerformance/SpeedTest/NarcissisticNumbers) |
| **C#: a method starts as quickly compiled, slow code** and is replaced after about 100 ms (.NET 10), so a short busy program may never reach the fast code. By design. | `[MethodImpl(MethodImplOptions.AggressiveOptimization)]` on the busy methods | [NarcissisticNumbers](33_ConcurrencyAndPerformance/SpeedTest/NarcissisticNumbers) |
| **F# 10: `MethodImplOptions.AggressiveOptimization` is ignored without a warning,** so a busy function that is called often stays slow for the first 100 ms. | `let inline`, so that the work is one long loop | [Runge-Kutta](33_ConcurrencyAndPerformance/SpeedTest/Runge-Kutta) |
| **F# 10: `pown` on `int64` is slow,** about 5 times slower than a multiplication loop in a busy search. | Known; the code says so | [NarcissisticNumbers](33_ConcurrencyAndPerformance/SpeedTest/NarcissisticNumbers) |
| **F# 10: loading a vector from an array checks the array bounds every time,** which made a busy loop 1.7 times slower. | `Vector.LoadUnsafe` with a reference to the first number | [GaussianElimination](33_ConcurrencyAndPerformance/SpeedTest/GaussianElimination) |
| **Java 25 and Kotlin: a loop that reads eight arrays at once is not turned into vector instructions,** but one that reads four is. | Two passes of four rows | [GaussianElimination](33_ConcurrencyAndPerformance/SpeedTest/GaussianElimination) |

### C3 0.8.7

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`std::math::bigint` holds 8192 bits at most.** By design. | A hand-written big integer | [Pi](01_Mathematics/NumberTheory/Pi) |
| **macOS: a stack trace ends after its first frame when built with `-O2`;** with `-O1` it is complete. | Build with `-O1` there | [StackTraces](30_ProgrammingLanguageComponents/StackTraces) |
| **A struct name in capitals only, such as `R2`, is rejected.** By design. | A name with small letters, `Vec2` | [K-MeansClustering](01_Mathematics/Statistics/K-MeansClustering) |
| **`io::printn` shows a float with 6 decimals:** 1e-7 prints as `0.000000`. | `%.17g` shows every digit | [AccuracyTests](01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/RESULTS.md) |

### D

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`real` differs by system:** 64 mantissa bits on x64 Linux and macOS, 113 on ARM and RISC-V Linux, 53 on ARM macOS and in Windows MSVC builds. By design. | Use `double`, or print only stable digits | [NthRoot](01_Mathematics/NumericalMethods/NthRoot), [ChebyshevCoefficients](01_Mathematics/NumericalMethods/ChebyshevCoefficients) |

### Dart

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`toStringAsFixed` throws above 20 decimals.** By design. | Work out the digits | [NthRoot](01_Mathematics/NumericalMethods/NthRoot) |

### Grain 0.7.3

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`Number.tan` is wrong near pi/4:** it returns exactly 1 from about 0.674 to 0.896; `tan(0.7)` should be 0.842. Bug. | `Number.sin(x) / Number.cos(x)` | [ThielesInterpolationFormula](01_Mathematics/NumericalMethods/ThielesInterpolationFormula) |
| **`/` on two whole numbers gives an exact fraction:** `7 / 2` prints `7/2`. By design. | `Number.trunc`, or multiply by 1.0 | [PolynomialLongDivision](01_Mathematics/NumericalMethods/PolynomialLongDivision) |
| **`**` binds no tighter than `*` and `/`:** `6.0 / 3.0 ** 2.0` is 4.0. | Put every power in parentheses | [NthRoot](01_Mathematics/NumericalMethods/NthRoot) |
| **Operators are not overloaded:** `use BigInt.{ (+) }` turns every `+` into the BigInt one. By design. | Write `Number.(+)` for counters | [Pi](01_Mathematics/NumberTheory/Pi) |
| **There is no format with a fixed number of decimals.** | Work out the digits | [NthRoot](01_Mathematics/NumericalMethods/NthRoot) |
| **There is no logarithm:** the `number` library has `exp` but no `log`, `ln`, `log2` or `log10`. | Sum a series | [BenfordsLaw](01_Mathematics/Statistics/BenfordsLaw) |
| **The last printed digit is not always the closest:** `11 / 9.0` gives `1.2222222222222224`, not `...223`. It reads back to the same number. | Left as it is, to show it | [AccuracyTests](01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/RESULTS.md) |
| **A float in a `let mut` variable uses more memory with every new value:** 8 million additions took about 550 MB, against 42 MB with an array cell. | Keep the sum in an array cell | [NumericalIntegration](01_Mathematics/NumericalMethods/NumericalIntegration) |
| **Plain `Number` arithmetic on large integers is slow:** `Int64` operators were about 4 times as fast. | `Int64` operators | [MonteCarloMethods](01_Mathematics/Statistics/MonteCarloMethods) |
| **Small helper functions are costly in a busy loop** (also in hand-written WebAssembly, wasmtime 51): 2 to 3 times slower. | Write the few steps inside the loop | [NarcissisticNumbers](33_ConcurrencyAndPerformance/SpeedTest/NarcissisticNumbers) |
| **A function marked `@unsafe` does not count references,** so the program stops with "Reference count of zero" after it calls normal functions with arrays or other objects. By design. | Only normal functions touch objects; `@unsafe` ones get memory addresses as numbers | [GaussianElimination](33_ConcurrencyAndPerformance/SpeedTest/GaussianElimination) |
| **`BigInt` is slow:** 10,000 digits of pi took 250 ms, and 8 ms with the same method on raw memory. | Large numbers written out with `WasmI64` | [PiDigits](33_ConcurrencyAndPerformance/SpeedTest/PiDigits) |

### Julia 1.13

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`sqrt` of a negative number is an error,** and that check keeps a loop from using vector instructions: it took twice as long. By design. | `Base.sqrt_llvm`, which has no check, where the numbers are never negative | [Runge-Kutta](33_ConcurrencyAndPerformance/SpeedTest/Runge-Kutta) |

### Mojo 1.2

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`format()` takes no precision** such as `{:.10f}`. | Write the decimals by hand | [ChebyshevCoefficients](01_Mathematics/NumericalMethods/ChebyshevCoefficients) |
| **`exp()`, `exp2()` and `**` with a fractional power are right to only about 11 digits:** `exp(2.0)` gives 7.389056098936909, not 7.38905609893065. Whole powers, `log`, `sin`, `cos` and `tan` matched the C library. | Print fewer digits. For more, call the C library: `external_call["exp", Float64](x)` | [Chi-squared test](01_Mathematics/Statistics/VerifyDistributionUniformity-Chi-SquaredTest) |
| **`var q, r = f()` does not compile when `f` returns lists,** because a list is not copied implicitly. | Index the tuple | [PolynomialLongDivision](01_Mathematics/NumericalMethods/PolynomialLongDivision) |
| **`%` and `//` are about twice as slow on `Int` as on `UInt`** in a busy loop, because they round down for negative numbers. By design. | `UInt` for values that are never negative | [NarcissisticNumbers](33_ConcurrencyAndPerformance/SpeedTest/NarcissisticNumbers) |
| **Indexing a `List` in a busy loop is slow:** the same loop through `unsafe_ptr()` was 5 times faster. | The plain form keeps the `List`, the fast one uses the pointer | [GaussianElimination](33_ConcurrencyAndPerformance/SpeedTest/GaussianElimination) |
| **A function from `OwnedDLHandle.get_function` cannot be stored in a struct,** because its type is tied to the library. | `library.borrow().get_function`, which gives a plain function; keep the library open | [PiDigits](33_ConcurrencyAndPerformance/SpeedTest/PiDigits) |
| **The warning "self recursive call will cause an infinite loop"** also appears for a recursive call in a `while` loop that does end. | Nothing; the program is right | [Compiler_04_SyntaxAnalyzer](31_InterpretersParsersAndVMs/Compiler/Compiler_04_SyntaxAnalyzer) |

### Nu 0.118

| What happens | What the examples do | Example |
| --- | --- | --- |
| **Dividing a float by zero is an error,** not infinity. By design. | Catch it | [SteffensensMethod](01_Mathematics/NumericalMethods/SteffensensMethod) |
| **`do { ... }` drops changes to `$env`,** and a closure cannot change a `mut` variable. By design. | `do --env { ... }` | [VerifyDistributionUniformity-naive](01_Mathematics/Statistics/VerifyDistributionUniformity-naive) |
| **A `def --env` call gets slower with every environment variable.** | Change a local copy and store it once | [K-MeansClustering](01_Mathematics/Statistics/K-MeansClustering) |
| **`$list \| update $i x` copies the whole list,** so it is slow in a loop, and `$a.$i = x` with a variable index is an error. | Build the list in one pass, or use `group-by` | [K-MeansClustering](01_Mathematics/Statistics/K-MeansClustering) |
| **Ranges only count up.** `4..0` is empty; 0.117 counted down. Changed in 0.118. | `(0..4 \| reverse)` | [ConvexHull](01_Mathematics/Geometry/ConvexHull) |
| **`from csv` gives strings,** not numbers. Changed in 0.118. | `into int` | [CSV-DataManipulation](03_FilesAndDataFormats/CSV-DataManipulation) |
| **Nearly equal floats compare as equal:** `0.0 < 1e-20` is false and `1e-16 == 0` is true. | Compare a quotient with 1, or scale the value up first | [NthRoot](01_Mathematics/NumericalMethods/NthRoot), [RootsOfAFunction](01_Mathematics/NumericalMethods/RootsOfAFunction) |
| **Floats inside a list or table show 2 decimals:** `print [0.1111111111111111]` shows `0.11`. By design. | Print each value by itself | [AccuracyTests](01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/RESULTS.md) |
| **`into string` drops the `.0`** of a whole float; string interpolation keeps it. | Use interpolation | [PolynomialLongDivision](01_Mathematics/NumericalMethods/PolynomialLongDivision) |
| **`$list ++= [$x]` copies the whole list,** so adding values one by one takes quadratic time: 40,000 took 5.7 seconds. | `generate`, or build the list in one pass | [Runge-Kutta](33_ConcurrencyAndPerformance/SpeedTest/Runge-Kutta) |
| **`append null` adds nothing** to a list. | Use another end mark | [Pi](01_Mathematics/NumberTheory/Pi) |
| **The default value of a closure parameter must be a constant,** so it cannot come from a variable. | Pass the value in | [GaussianElimination](33_ConcurrencyAndPerformance/SpeedTest/GaussianElimination) |
| **`input` waits for a console** when the input comes from a pipe. | Read it with `findstr` (Windows) or `cat` | [UserInput_text](06_UserInterface/Console/UserInput_text) |

### Odin 2026-12

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`%f` shows 3 decimals:** 0.1 prints as `0.100`. | `fmt.println` shows every digit | [AccuracyTests](01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/RESULTS.md) |

### Python

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`sum()` of floats is more exact since 3.12:** `sum([0.1] * 10)` is 1.0; in 3.11 it is 0.9999999999999999, like a plain loop. By design. | Print only digits that both give | [NumericalIntegration](01_Mathematics/NumericalMethods/NumericalIntegration) |
| **`ctypes`: `library["name"]` gives a new function object every time,** without the `argtypes` set before; a pointer is then cut to 32 bits and the program crashes. By design. | `getattr(library, "name")`, which keeps the object | [WindowManagement](06_UserInterface/GUIandGraphics/WindowManagement) |

### Rust

| What happens | What the examples do | Example |
| --- | --- | --- |
| **The sum of no floats is -0.0,** which prints as `-0.0`. | Add 0.0 to the sum | [MergeAndAggregateDatasets](01_Mathematics/Statistics/MergeAndAggregateDatasets) |
| **`gen` is a reserved word since the 2024 edition.** By design. | Write `r#gen` | [VerifyDistributionUniformity-naive](01_Mathematics/Statistics/VerifyDistributionUniformity-naive) |

### TinyGo 0.45

| What happens | What the examples do | Example |
| --- | --- | --- |
| **The Mac headers lack `dlfcn.h`,** and `static` C functions that return a pointer are defined twice. | Declare the functions in the C comment, not `static`; link with `-undefined dynamic_lookup` | [CallFunctionFromSharedLibrary](32_OSSystemAndInterop/CallFunctionFromSharedLibrary) |
| **Functions that a C header defines as macros cannot be called,** as all of those in `gmp.h`. | Declare them under their real names, such as `__gmpz_mul` | [PiDigits](33_ConcurrencyAndPerformance/SpeedTest/PiDigits) |

### TypeScript

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`toISOString()` gives the UTC date:** for a date made at local midnight, that is the day before in time zones east of UTC. By design. | Format the date in local time | [MergeAndAggregateDatasets](01_Mathematics/Statistics/MergeAndAggregateDatasets) |
| **`Math.max(...list)` fails on long lists,** because every item becomes an argument: Node 22 works with 100,000 items and overflows the stack with 120,000; Bun 1.5 works with 500,000. By design. | Known; the list has 100,000 items | [Statistics-NormalDistribution](01_Mathematics/Statistics/Statistics-NormalDistribution) |
| **Node only strips types:** an `enum` or `constructor(public x: number)` is an error, and so are decorators. Bun runs all three. | Constant objects and declared fields; an `enum` or decorator only where the task is about it | [NamingConventions](30_ProgrammingLanguageComponents/NamingConventions), [Metaprogramming](30_ProgrammingLanguageComponents/Metaprogramming) |
| **Node 22 has no `import.meta.main`:** the value is undefined, so the program prints nothing and reports no error. | Call `main()` directly | [WordleComparison](12_TextProcessingAndWordGames/WordleComparison) |
| **Node 22 cannot call native libraries;** Bun can, with `bun:ffi`. | `bun:ffi`, and a fallback in Node | [CallFunctionFromSharedLibrary](32_OSSystemAndInterop/CallFunctionFromSharedLibrary) |
| **`%` is slow on numbers above 32 bits:** about 4 times slower than `Math.floor` and a subtraction in a busy loop (Bun 1.5, Node 22). By design. | `n - Math.floor(n / 1000) * 1000` | [NarcissisticNumbers](33_ConcurrencyAndPerformance/SpeedTest/NarcissisticNumbers) |

### V 0.5.3

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`int` is 64 bits wide;** it was 32. A `string` takes 24 bytes; it was 16. Changed in 0.5.3. | `i32(x)` reads a signed 32-bit value | [VariableSize_Get](30_ProgrammingLanguageComponents/VariableSize_Get), [TwosComplement](01_Mathematics/NumberTheory/TwosComplement) |
| **A line that starts with `+` or `-` at the same indentation is a new statement.** Usually a compile error, but `+ a * b` was dropped without a message and the result was wrong. | End the line before with the operator | [MatrixChainMultiplication](01_Mathematics/LinearAlgebra/MatrixChainMultiplication) |
| **A function named `cleanup` runs by itself when the program ends.** Given to `at_exit` as well, it runs twice. | Another name, here `on_exit` | [ProgramTermination](32_OSSystemAndInterop/ProgramTermination) |
| **The `json` module is gone.** Changed in 0.5.3. | `x.json2` | [JSON](03_FilesAndDataFormats/JSON) |
| **A whole number above 2,147,483,647 needs a type,** although `int` is 64 bits wide: `n := 7800000000` does not compile. | A float, or `i64(7800000000)` | [LogisticCurveFitting](01_Mathematics/Statistics/LogisticCurveFittingInEpidemiology) |
| **`?&Node[int]{...}` is rejected.** Changed in 0.5.3. | Give a plain `&Node[int]{...}` | [Singly-linked list](08_DataStructures/Singly-linkedList_ElementDefinition) |
| **`v` builds without optimization unless told to:** the speed test ran 3 to 6 times faster with `-prod`. By design. | Build the speed tests with `-prod` | [NarcissisticNumbers](33_ConcurrencyAndPerformance/SpeedTest/NarcissisticNumbers/RESULTS.md) |
| **`math.sqrt` and `for mut y in ys` keep a loop from using vector instructions:** the first is compiled separately, the second calls a function for every value. Since 0.5.3; the loop took twice as long. | `C.sqrt`, and `ys[i]` in a function marked `@[direct_array_access]` | [Runge-Kutta](33_ConcurrencyAndPerformance/SpeedTest/Runge-Kutta) |
| **`usize` is out of date,** which is a warning in a normal build and an error with `-prod`. Changed in 0.5.3. | `uint`, which has the same size | [PiDigits](33_ConcurrencyAndPerformance/SpeedTest/PiDigits) |
| **`f64(w.elapsed().nanoseconds())` does not compile in a generic function** ("cannot use `i64` as `f64`"); in a plain function it does. Bug. | A plain function that takes texts | [NarcissisticNumbers](33_ConcurrencyAndPerformance/SpeedTest/NarcissisticNumbers) |
| **A C function that only has a `fn C.` declaration may not compile** ("call to undeclared function"), depending on which C compiler V picks. | Include the C header as well | [_WindowCreation](06_UserInterface/GUIandGraphics/_WindowCreation) |

### Vala 0.56

| What happens | What the examples do | Example |
| --- | --- | --- |
| **A class name shorter than three characters is rejected.** By design. | A longer name | [CumulativeStandardDeviation](01_Mathematics/Statistics/CumulativeStandardDeviation) |
| **A float in a string template uses 17 digits:** 2/9 prints as `0.22222222222222221`. By design. | Left as it is, to show it | [AccuracyTests](01_Mathematics/FloatingPointAndAccuracy/AccuracyTests/RESULTS.md) |
| **A do-while test on a variable that only the loop body sets is rejected.** | Give it a starting value | [Gauss-Legendre quadrature](01_Mathematics/NumericalMethods/NumericalIntegration-Gauss-LegendreQuadrature) |
| **A struct named `Complex` does not compile:** it becomes `_Complex` in the generated C, which is a C keyword. | Another name | [RootsOfAQuadraticFunction](01_Mathematics/NumericalMethods/RootsOfAQuadraticFunction) |
| **A slice does not keep its array alive:** `foreach (var l in s.split("\n")[1:])` reads freed memory, which gives `(null)` or a crash. Bug. | Keep the whole array in a variable first | [MergeAndAggregateDatasets](01_Mathematics/Statistics/MergeAndAggregateDatasets) |
| **`a[f()]++` calls `f()` twice,** once to read and once to write, so a function that changes something gives wrong results without an error. `a[f()] += 1` calls it once. Bug. | Call the function first | [VerifyDistributionUniformity-naive](01_Mathematics/Statistics/VerifyDistributionUniformity-naive) |
| **`valac` builds without optimization unless told to:** the speed test ran 2 to 5 times faster with `-X -O2`. By design. | Build the speed tests with `-X -O2` | [NarcissisticNumbers](33_ConcurrencyAndPerformance/SpeedTest/NarcissisticNumbers/RESULTS.md) |
| **A struct goes to a C function as a copy.** A library that compares addresses to see that it changes one of its inputs, as GMP does, then gives wrong results or crashes. By design. | `ref` on every struct parameter | [PiDigits](33_ConcurrencyAndPerformance/SpeedTest/PiDigits) |
| **`powers[d].part[3] = 1` changes a copy** when `powers` is an array of structs that hold an array, so nothing is stored, without a warning. Bug. | Fill a struct variable and assign the whole struct | [NarcissisticNumbers](33_ConcurrencyAndPerformance/SpeedTest/NarcissisticNumbers) |

### WebAssembly (WASI preview 1)

| What happens | What the examples do | Example |
| --- | --- | --- |
| **There is no sine, cosine, exponential or power instruction, and no way to turn a float into text.** By design. | Hand-written functions | [NthRoot](01_Mathematics/NumericalMethods/NthRoot), [ChebyshevCoefficients](01_Mathematics/NumericalMethods/ChebyshevCoefficients) |

### Zig 0.17

| What happens | What the examples do | Example |
| --- | --- | --- |
| **A width makes a positive signed number print with a plus sign:** `{d:>5}` prints an `i32` 5 as `   +5`. | Print an unsigned number | [VerifyDistributionUniformity-naive](01_Mathematics/Statistics/VerifyDistributionUniformity-naive) |
