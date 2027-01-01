// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
// Note (F# 10): only some functions of a script are compiled to fast code at once, so the busy loops are `inline`.
#nowarn "9" "51"
open System
open System.Diagnostics
open System.Reflection
open System.Runtime.InteropServices
open System.Text

let billion = 1_000_000_000UL

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
let inline oneDigitAtATime n =
    let passes = n + 10
    let rest = Array.create (passes * 10 / 3 + 10) 2u
    let digits = Array.zeroCreate<char> passes
    for don in 0 .. passes - 1 do
        let mutable carry = 0u
        for i in rest.Length - 1 .. -1 .. 1 do
            let odd = uint32 (2 * i + 1)
            let number = rest[i] * 10u + carry
            let whole = number / odd
            rest[i] <- number - whole * odd
            carry <- whole * uint32 i
        let number = rest[0] * 10u + carry
        let mutable digit = number / 10u
        rest[0] <- number % 10u
        // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if digit = 10u then
            digit <- 0u
            let mutable last = don - 1
            while digits[last] = '9' do
                digits[last] <- '0'
                last <- last - 1
            digits[last] <- digits[last] + char 1
        digits[don] <- char (uint32 '0' + digit)
    String(digits, 0, n)

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
let inline nineDigitsAtATime n =
    let passes = (n + 7) / 9 + 1
    let rest = Array.create (passes * 30 + 10) 2u
    let groups = Array.zeroCreate<uint64> passes
    for don in 0 .. passes - 1 do
        let mutable carry = 0UL
        for i in (passes - don) * 30 + 9 .. -1 .. 1 do
            let odd = uint64 (2 * i + 1)
            let number = uint64 rest[i] * billion + carry
            let whole = number / odd
            rest[i] <- uint32 (number - whole * odd)
            carry <- whole * uint64 i
        if don = 0 then
            carry <- carry + 2UL * billion // the first group is 3141592653
        elif carry >= billion then
            carry <- carry - billion
            let mutable last = don - 1
            while groups[last] = billion - 1UL do
                groups[last] <- 0UL
                last <- last - 1
            groups[last] <- groups[last] + 1UL
        groups[don] <- carry
    (groups |> Array.map (fun group -> group.ToString "D9") |> String.concat "").Substring(0, n)

// The functions of GMP, a library for large whole numbers, that this program uses. An mpz_t is a number of any size.
[<Struct; StructLayout(LayoutKind.Sequential)>]
type Parts =
    val mutable Allocated: int
    val mutable Size: int
    val mutable Limbs: nativeint

[<DllImport("gmp", EntryPoint = "__gmpz_init")>]
extern void mpz_init(nativeint x)
[<DllImport("gmp", EntryPoint = "__gmpz_clear")>]
extern void mpz_clear(nativeint x)
[<DllImport("gmp", EntryPoint = "__gmpz_import")>]
extern void mpz_import(nativeint x, unativeint count, int order, unativeint size, int endian, unativeint nails, uint64& from)
[<DllImport("gmp", EntryPoint = "__gmpz_mul")>]
extern void mpz_mul(nativeint x, nativeint a, nativeint b)
[<DllImport("gmp", EntryPoint = "__gmpz_addmul")>]
extern void mpz_addmul(nativeint x, nativeint a, nativeint b)
[<DllImport("gmp", EntryPoint = "__gmpz_submul")>]
extern void mpz_submul(nativeint x, nativeint a, nativeint b)
[<DllImport("gmp", EntryPoint = "__gmpz_ui_pow_ui")>]
extern void mpz_ui_pow_ui(nativeint x, CULong number, CULong exponent)
[<DllImport("gmp", EntryPoint = "__gmpz_sqrt")>]
extern void mpz_sqrt(nativeint x, nativeint a)
[<DllImport("gmp", EntryPoint = "__gmpz_tdiv_q")>]
extern void mpz_tdiv_q(nativeint x, nativeint a, nativeint b)
[<DllImport("gmp", EntryPoint = "__gmpz_get_str")>]
extern nativeint mpz_get_str(byte[] text, int numberBase, nativeint x)

// verify says where the library is; without it the system looks for "gmp" itself.
NativeLibrary.SetDllImportResolver(
    Assembly.GetExecutingAssembly(),
    fun name _ _ ->
        match Environment.GetEnvironmentVariable "EXAMPLE_LIBRARY" with
        | null -> NativeLibrary.Load name
        | path -> NativeLibrary.Load path
)

// mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
let set number (value: uint64) =
    let mutable value = value
    mpz_import (number, 1un, -1, 8un, 0, 0un, &value)

let big value =
    let number = Marshal.AllocHGlobal(Marshal.SizeOf<Parts>())
    mpz_init number
    set number value
    number

let free numbers =
    for number in numbers do
        mpz_clear number
        Marshal.FreeHGlobal number

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
let rec addTerms (a: uint64) (b: uint64) : struct (nativeint * nativeint * nativeint) =
    if b - a <= 32UL then
        let p, q, t, factor = big 1UL, big 1UL, big 0UL, big 0UL
        for k in a .. b - 1UL do
            if k > 0UL then
                set factor ((6UL * k - 5UL) * (2UL * k - 1UL) * (6UL * k - 1UL))
                mpz_mul (p, p, factor)
                set factor (k * k * k)
                mpz_mul (q, q, factor)
                mpz_mul (t, t, factor)
                set factor 10939058860032000UL
                mpz_mul (q, q, factor)
                mpz_mul (t, t, factor)
            set factor (545140134UL * k + 13591409UL)
            if k % 2UL = 1UL then mpz_submul (t, p, factor) else mpz_addmul (t, p, factor)
        free [ factor ]
        struct (p, q, t)
    else
        let middle = (a + b) / 2UL
        let struct (p, q, t) = addTerms a middle
        let struct (p2, q2, t2) = addTerms middle b
        mpz_mul (t, t, q2)
        mpz_addmul (t, p, t2)
        mpz_mul (p, p, p2)
        mpz_mul (q, q, q2)
        free [ p2; q2; t2 ]
        struct (p, q, t)

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
let allAtOnce n =
    let struct (p, q, t) = addTerms 0UL (uint64 n / 14UL + 2UL)
    let root, factor = big 0UL, big 10005UL
    mpz_ui_pow_ui (root, CULong 10u, CULong(uint32 (2 * n + 10)))
    mpz_mul (root, root, factor)
    mpz_sqrt (root, root) // has 6 digits more than needed
    mpz_mul (q, q, root)
    set factor 426880UL
    mpz_mul (q, q, factor)
    set factor 1_000_000UL
    mpz_mul (t, t, factor)
    mpz_tdiv_q (q, q, t)
    let digits = Array.zeroCreate<byte> (n + 2)
    mpz_get_str (digits, 10, q) |> ignore
    free [ p; q; t; root; factor ]
    Encoding.ASCII.GetString(digits, 0, n)

let inline report name n ([<InlineIfLambda>] piDigits: int -> string) =
    let clock = Stopwatch.StartNew()
    let digits = piDigits n
    let ms = clock.Elapsed.TotalMilliseconds
    let sum = digits |> Seq.sumBy (fun digit -> int digit - int '0')
    printfn $"{name}, {n} digits: ends in {digits.Substring(n - 10)}, sum of the digits = {sum}"
    eprintfn $"{name}, {n} digits: {ms:F3} ms"

report "One digit at a time" 1000 (fun n -> oneDigitAtATime n)
report "Nine digits at a time" 1000 (fun n -> nineDigitsAtATime n)
report "All at once" 1000 (fun n -> allAtOnce n)
report "All at once" 10000 (fun n -> allAtOnce n)
