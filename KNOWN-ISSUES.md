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
| **ARM: `a * b + c` may be rounded once instead of twice** (fused multiply-add), which changes the last digits. By design. Seen in Go, V and Vala; other CPUs with this instruction, such as RISC-V, can do the same. | Go: `float64(a * b)` forces the rounding. V: `v -cflags -ffp-contract=off`. Vala: `valac -X -ffp-contract=off` | [GaussianElimination](01_Mathematics/LinearAlgebra/GaussianElimination), [DeterminantAndPermanent](01_Mathematics/LinearAlgebra/DeterminantAndPermanent) |
| **macOS has no `libm.so.6`.** A program that loads the math library by its Linux name crashes. | Vala: fall back to `dlopen (null, 2)`, or call GLib's `Math` | [RootsOfUnity](01_Mathematics/General/RootsOfUnity) |
| **macOS: clang rejects `"\u0004"`** in the C code that Vala generates. | Write `"\x04"` | [SynchronousConcurrency](33_ConcurrencyAndPerformance/SynchronousConcurrency) |

## All languages with 64-bit floats

| What happens | What the examples do | Example |
| --- | --- | --- |
| **Two formulas for the same value rarely agree to the last bit,** so `==` between them fails. | Compare within a small tolerance | [CumulativeStandardDeviation](01_Mathematics/Statistics/CumulativeStandardDeviation) |
| **Waiting until two steps are exactly equal may never end:** Newton's method can jump between two neighbouring values forever. | Stop when the step is small enough | [Gauss-Legendre quadrature](01_Mathematics/NumericalMethods/NumericalIntegration-Gauss-LegendreQuadrature) |
| **Digits after about the 17th are not digits of the answer,** only the exact value of the stored float. | Say so in the file header | [NthRoot](01_Mathematics/NumericalMethods/NthRoot) |
| **Some formatters fill up with zeros** instead of printing the exact value: 0.1 with 30 decimals. Java, Kotlin, V 0.5.3, Zig 0.17. | Java and Kotlin: `BigDecimal`. V and Zig: work out the digits | [NthRoot](01_Mathematics/NumericalMethods/NthRoot) |

## By language

### C

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`-std=c17` hides `M_PI`** on Linux and Windows; macOS keeps it. By design. | Define the constant | [ChebyshevCoefficients](01_Mathematics/NumericalMethods/ChebyshevCoefficients) |

### C# and F#, Java and Kotlin

| What happens | What the examples do | Example |
| --- | --- | --- |
| **C#: `System.Drawing.Bitmap` works on Windows only.** By design. | A small image class | [BilinearInterpolation](01_Mathematics/NumericalMethods/BilinearInterpolation) |
| **Number formats follow the system's language:** 0.5 prints as `0,50` on a German system. By design. | Java and Kotlin: `Locale.ROOT`. .NET: the invariant culture | [ChebyshevCoefficients](01_Mathematics/NumericalMethods/ChebyshevCoefficients) |
| **Java and Kotlin: `%.10g` keeps trailing zeros,** unlike C. By design. | `BigDecimal` rounds and strips them | [Gauss-Legendre quadrature](01_Mathematics/NumericalMethods/NumericalIntegration-Gauss-LegendreQuadrature) |
| **C# and F#: the `E` format writes three exponent digits,** `e-007`. By design. | Remove the extra zero, or use a custom format | [Runge-KuttaMethod](01_Mathematics/NumericalMethods/Runge-KuttaMethod) |

### C3 0.8.7

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`std::math::bigint` holds 8192 bits at most.** By design. | A hand-written big integer | [Pi](01_Mathematics/NumberTheory/Pi) |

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

### Mojo 1.2

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`format()` takes no precision** such as `{:.10f}`. | Write the decimals by hand | [ChebyshevCoefficients](01_Mathematics/NumericalMethods/ChebyshevCoefficients) |
| **`var q, r = f()` does not compile when `f` returns lists,** because a list is not copied implicitly. | Index the tuple | [PolynomialLongDivision](01_Mathematics/NumericalMethods/PolynomialLongDivision) |

### Nu 0.118

| What happens | What the examples do | Example |
| --- | --- | --- |
| **Dividing a float by zero is an error,** not infinity. By design. | Catch it | [SteffensensMethod](01_Mathematics/NumericalMethods/SteffensensMethod) |
| **Ranges only count up.** `4..0` is empty; 0.117 counted down. Changed in 0.118. | `(0..4 \| reverse)` | [ConvexHull](01_Mathematics/Geometry/ConvexHull) |
| **`from csv` gives strings,** not numbers. Changed in 0.118. | `into int` | [CSV-DataManipulation](03_FilesAndDataFormats/CSV-DataManipulation) |
| **Nearly equal floats compare as equal:** `0.0 < 1e-20` is false and `1e-16 == 0` is true. | Compare a quotient with 1, or scale the value up first | [NthRoot](01_Mathematics/NumericalMethods/NthRoot), [RootsOfAFunction](01_Mathematics/NumericalMethods/RootsOfAFunction) |
| **`into string` drops the `.0`** of a whole float; string interpolation keeps it. | Use interpolation | [PolynomialLongDivision](01_Mathematics/NumericalMethods/PolynomialLongDivision) |
| **`append null` adds nothing** to a list. | Use another end mark | [Pi](01_Mathematics/NumberTheory/Pi) |
| **`input` waits for a console** when the input comes from a pipe. | Read it with `findstr` (Windows) or `cat` | [UserInput_text](06_UserInterface/Console/UserInput_text) |

### TinyGo 0.45

| What happens | What the examples do | Example |
| --- | --- | --- |
| **The Mac headers lack `dlfcn.h`,** and `static` C functions that return a pointer are defined twice. | Declare the functions in the C comment, not `static`; link with `-undefined dynamic_lookup` | [CallFunctionFromSharedLibrary](32_OSSystemAndInterop/CallFunctionFromSharedLibrary) |

### V 0.5.3

| What happens | What the examples do | Example |
| --- | --- | --- |
| **`int` is 64 bits wide;** it was 32. A `string` takes 24 bytes; it was 16. Changed in 0.5.3. | `i32(x)` reads a signed 32-bit value | [VariableSize_Get](30_ProgrammingLanguageComponents/VariableSize_Get), [TwosComplement](01_Mathematics/NumberTheory/TwosComplement) |
| **A line that starts with `+` or `-` at the same indentation is a new statement.** Usually a compile error, but `+ a * b` was dropped without a message and the result was wrong. | End the line before with the operator | [MatrixChainMultiplication](01_Mathematics/LinearAlgebra/MatrixChainMultiplication) |
| **A function named `cleanup` runs by itself when the program ends.** Given to `at_exit` as well, it runs twice. | Known, not changed yet | [ProgramTermination](32_OSSystemAndInterop/ProgramTermination) |
| **The `json` module is gone.** Changed in 0.5.3. | `x.json2` | [JSON](03_FilesAndDataFormats/JSON) |
| **`?&Node[int]{...}` is rejected.** Changed in 0.5.3. | Give a plain `&Node[int]{...}` | [Singly-linked list](08_DataStructures/Singly-linkedList_ElementDefinition) |

### Vala 0.56

| What happens | What the examples do | Example |
| --- | --- | --- |
| **A class name shorter than three characters is rejected.** By design. | A longer name | [CumulativeStandardDeviation](01_Mathematics/Statistics/CumulativeStandardDeviation) |
| **A do-while test on a variable that only the loop body sets is rejected.** | Give it a starting value | [Gauss-Legendre quadrature](01_Mathematics/NumericalMethods/NumericalIntegration-Gauss-LegendreQuadrature) |
| **A struct named `Complex` does not compile:** it becomes `_Complex` in the generated C, which is a C keyword. | Another name | [RootsOfAQuadraticFunction](01_Mathematics/NumericalMethods/RootsOfAQuadraticFunction) |

### WebAssembly (WASI preview 1)

| What happens | What the examples do | Example |
| --- | --- | --- |
| **There is no sine, cosine, exponential or power instruction, and no way to turn a float into text.** By design. | Hand-written functions | [NthRoot](01_Mathematics/NumericalMethods/NthRoot), [ChebyshevCoefficients](01_Mathematics/NumericalMethods/ChebyshevCoefficients) |
