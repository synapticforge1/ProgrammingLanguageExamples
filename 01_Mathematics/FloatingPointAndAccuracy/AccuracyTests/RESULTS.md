# How each language divides, prints and rounds

The programs in [`no_round`](no_round) and [`rounded`](rounded) do the same work in 24 languages. Nothing is adjusted to
make the outputs equal: each program uses its language's own 64-bit division, its own rounding function and its default
way of printing a float.

- `no_round` divides 27 whole numbers (1 to 18, and 56998 to 57006) by 9 and prints the results.
- `rounded` divides the same numbers by 9, and 1 to 18 also by 7, and keeps 10 significant digits with a function named
  `sciround`.

These results come from macOS on ARM. Windows, Linux and RISC-V have not been run yet. Each language's full output is in
its `expected_output.<language>.txt`; TinyGo prints the same as Go. The versions are in the [last table](#versions).

## In short

- **The division is the same everywhere:** every language gives the 64-bit float closest to the exact answer.
- **The printing is not.** C, C++, D and C3 hide most of the digits, so their text does not read back to the same number.
- **The rounding functions differ on halves:** 2.5 becomes 3 in 15 languages and 2 in the other 9.
- **In `rounded`, all languages calculate the same 45 numbers.** Only the printed text differs.

## Default printing

"Reads back" means that turning the printed text into a float again gives exactly the same number, for all 27 values of
`no_round`.

| Language | Printed with | Digits shown | Reads back | 9 / 9 | 1 / 9 | 56998 / 9 |
| --- | --- | --- | --- | --- | --- | --- |
| Python | `print(x)` | as many as needed | yes | `1.0` | `0.1111111111111111` | `6333.111111111111` |
| Dart | `print(x)` | as many as needed | yes | `1.0` | `0.1111111111111111` | `6333.111111111111` |
| Java | `System.out.println(x)` | as many as needed | yes | `1.0` | `0.1111111111111111` | `6333.111111111111` |
| Kotlin | `println(x)` | as many as needed | yes | `1.0` | `0.1111111111111111` | `6333.111111111111` |
| Swift | `print(x)` | as many as needed | yes | `1.0` | `0.1111111111111111` | `6333.111111111111` |
| Julia | `println(x)` | as many as needed | yes | `1.0` | `0.1111111111111111` | `6333.111111111111` |
| V | `println(x)` | as many as needed | yes | `1.0` | `0.1111111111111111` | `6333.111111111111` |
| Mojo | `print(x)` | as many as needed | yes | `1.0` | `0.1111111111111111` | `6333.111111111111` |
| Nu | `print $x` | as many as needed | yes | `1.0` | `0.1111111111111111` | `6333.111111111111` |
| Grain | `print(x)` | as many as needed; the last can be one off | yes | `1.0` | `0.1111111111111111` | `6333.111111111111` |
| Rust | `println!("{}", x)` | as many as needed | yes | `1` | `0.1111111111111111` | `6333.111111111111` |
| Go, TinyGo | `fmt.Println(x)` | as many as needed | yes | `1` | `0.1111111111111111` | `6333.111111111111` |
| Zig | `print("{}\n", .{x})` | as many as needed | yes | `1` | `0.1111111111111111` | `6333.111111111111` |
| Odin | `fmt.println(x)` | as many as needed | yes | `1` | `0.1111111111111111` | `6333.111111111111` |
| TypeScript | `console.log(x)` | as many as needed | yes | `1` | `0.1111111111111111` | `6333.111111111111` |
| C#, F# | `Console.WriteLine(x)` | as many as needed | yes | `1` | `0.1111111111111111` | `6333.111111111111` |
| Vala | `print(@"$x\n")` | up to 17 | yes | `1` | `0.1111111111111111` | `6333.1111111111113` |
| WebAssembly | written by hand (it has no default) | always 17 | yes | `1.0000000000000000` | `0.11111111111111110` | `6333.1111111111113` |
| C | `printf("%g\n", x)` (it has no default) | up to 6 | **no** | `1` | `0.111111` | `6333.11` |
| C++ | `std::cout << x` | up to 6 | **no** | `1` | `0.111111` | `6333.11` |
| D | `writeln(x)` | up to 6 | **no** | `1` | `0.111111` | `6333.11` |
| C3 | `io::printn(x)` | always 6 decimals | **no** | `1.000000` | `0.111111` | `6333.111111` |

In C, C++, D and C3 only the three whole results (1, 2 and 6334) read back to the same number.

Things to know:

- **To see every digit** in C, C3 and D, print with `%.17g`; in C++, use `std::setprecision(17)`, or
  `std::println("{}", x)`, which shows as many digits as needed.
- **17 digits are always enough, but often more than needed.** 2 / 9 prints as `0.2222222222222222` in most languages
  and as `0.22222222222222221` in Vala and WebAssembly. Both mean the same number.
- **Grain sometimes picks a digit that is not the closest:** 11 / 9 prints as `1.2222222222222224` and not
  `1.2222222222222223`. The same happens for 13, 15 and 17. The text still reads back to the same number.
- **Nu shows floats inside a list or table with 2 decimals:** `print [0.1111111111111111]` shows `0.11`.
- **F# has several ways to print.** For 1 / 9, `printfn "%A"` gives `0.1111111111`, and `%f` and `%g` give `0.111111`.
- **C# and F# follow the system's language:** with German settings, `Console.WriteLine` prints `0,1111111111111111`. The
  programs choose the invariant culture, so the output is always the same.
- **In Grain, dividing two whole numbers does not give a float:** `1 / 9` prints `1/9`, an exact fraction.
- **In Go, Zig, Odin and Mojo, `0.1 + 0.2` written with literals prints 0.3,** because the compiler calculates it more
  exactly than a 64-bit float. With variables, all four print `0.30000000000000004`.

## Rounding halves

What the rounding function used in `rounded` does with a number exactly between two whole numbers:

| A half goes | 2.5 | -2.5 | Languages (function) |
| --- | --- | --- | --- |
| away from zero | 3 | -3 | C, Vala, D, V, C3, Odin (`round`), C++ (`std::round`), Go, TinyGo (`math.Round`), Zig (`@round`), Swift (`rounded()`), Dart (`roundToDouble()`), Nu (`math round`) |
| up | 3 | -2 | Java, TypeScript (`Math.round`) |
| to the even neighbour | 2 | -2 | Python, Julia, Mojo, F#, Kotlin (`round`), C# (`Math.Round`), Grain (`Number.round`), Rust (`round_ties_even`), WebAssembly (`f64.nearest`) |

Many languages have a second function with another rule:

| Language | Function | 2.5 |
| --- | --- | --- |
| Rust | `round()` | 3 |
| Kotlin | `roundToLong()` | 3 (and -2.5 gives -2) |
| C# | `Math.Round(x, MidpointRounding.AwayFromZero)` | 3 |
| Java | `Math.rint(x)` | 2 |
| Go | `math.RoundToEven(x)` | 2 |
| Swift | `rounded(.toNearestOrEven)` | 2 |

## The results of `rounded`

All 24 languages calculate the same 45 numbers, although they round halves differently: none of these values is exactly
a half at the 10th digit, so the rule for halves is never needed. What differs is the text:

| Language | 1 / 9 | 5 / 9 | 9 / 9 | 56998 / 9 |
| --- | --- | --- | --- | --- |
| Python, Dart, Java, Kotlin, Swift, Julia, V, Mojo, Nu, Grain | `0.1111111111` | `0.5555555556` | `1.0` | `6333.111111` |
| Rust, Go, TinyGo, Zig, Odin, TypeScript, C#, F# | `0.1111111111` | `0.5555555556` | `1` | `6333.111111` |
| Vala | `0.11111111110000001` | `0.55555555560000003` | `1` | `6333.1111110000002` |
| WebAssembly | `0.11111111110000001` | `0.55555555560000003` | `1.0000000000000000` | `6333.1111110000002` |
| C, C++, D | `0.111111` | `0.555556` | `1` | `6333.11` |
| C3 | `0.111111` | `0.555556` | `1.000000` | `6333.111111` |

- **Rounding to 10 digits does not store 10 digits.** A 64-bit float cannot hold 0.1111111111 exactly. Vala and
  WebAssembly show 17 digits, so they show the difference.
- **`sciround` uses scientific rounding, decided by the one digit after the 10th.** Above 5 goes up and below 5 goes down. At 5, an
  odd 10th digit goes up and an even one stays. Three results differ from ordinary rounding:

  | Division | More digits | `sciround` | Ordinary rounding |
  | --- | --- | --- | --- |
  | 1 / 7 | 0.142857142857... | 0.1428571428 | 0.1428571429 |
  | 10 / 7 | 1.42857142857... | 1.428571428 | 1.428571429 |
  | 17 / 7 | 2.42857142857... | 2.428571428 | 2.428571429 |

  In all three the 10th digit is 8 and the next one is 5, so the 8 stays. Ordinary rounding also looks at the digits after
  the 5, and they make the value more than half.

## How this was checked

A separate Python program calculated every expected number with exact fractions. It compared all 27 and 45 printed values
of each language with them. Where a language prints as many digits as needed, or 17, the text had to read back to exactly the
expected float. The shorter text of C, C++, D and C3 had to be that float correctly rounded to the digits shown; these four
were also run once with `%.17g` (in C++ `std::setprecision(17)`), to see that they calculate the same numbers. Every value
passed.

## Versions

| Language | Version | Language | Version | Language | Version |
| --- | --- | --- | --- | --- | --- |
| C, C++ | Zig 0.17.1 (Clang 22.1.8) | Python | 3.14.11 | Dart | 3.14.0 |
| Zig | 0.17.1 | Julia | 1.13.6 | TypeScript | Deno 2.9.10 |
| C3 | 0.8.7 | Nu | 0.118.0 | Java | 25.0.5 |
| Odin | dev-2026-12 | Go | 1.27.5 | Kotlin | 2.5.0 |
| D | LDC 1.43.0 | TinyGo | 0.45.0 | C#, F# | .NET SDK 10.0.101 |
| V | 0.5.3 | Rust | 1.102.0-nightly | Mojo | 1.2.0 |
| Vala | 0.56.19 | Swift | 6.4.4 | Grain | 0.7.3 |
| WebAssembly | wasmtime 51.0.0 | | | | |
