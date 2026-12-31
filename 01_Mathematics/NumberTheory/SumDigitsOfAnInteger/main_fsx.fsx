// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let sumDigits (num: int64) (b: int64) : int64 =
    let mutable n = abs num
    let mutable sum = 0L
    while n >= b do
        sum <- sum + n % b
        n <- n / b
    sum + n

printfn "%d" (sumDigits 1L 10L)
printfn "%d" (sumDigits 12345L 10L)
printfn "%d" (sumDigits -123045L 10L)
printfn "%d" (sumDigits 0xfeL 16L)
printfn "%d" (sumDigits 0xf0eL 16L)
