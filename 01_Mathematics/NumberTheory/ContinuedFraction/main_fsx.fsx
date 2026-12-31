// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The fraction is held exactly as P/Q with bigint (backward loop: P, Q = b*Q, a*Q + P); the 50 digits come from one long division, rounded half to even.
open System
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

let sqrt2 n = if n > 0 then (2, 1) else (1, 1)
let napier n = if n > 0 then (n, (if n > 1 then n - 1 else 1)) else (2, 1)
let pi n = if n > 0 then (6, (2 * n - 1) * (2 * n - 1)) else (3, 1)

let calc (f: int -> int * int) (n: int) : string =
    let mutable p = 0I
    let mutable q = 1I
    for ni in n .. -1 .. 1 do
        let (a, b) = f ni
        let np = bigint b * q
        q <- bigint a * q + p
        p <- np
    let r = bigint (fst (f 0)) * q + p
    let mutable rem = 0I
    let mutable quo = bigint.DivRem(r * bigint.Pow(10I, 50), q, &rem)
    let c = compare (rem * 2I) q
    if c > 0 || (c = 0 && not quo.IsEven) then quo <- quo + 1I
    let s = quo.ToString().PadLeft(51, '0')
    s.Substring(0, s.Length - 50) + "." + s.Substring(s.Length - 50)

printfn "sqrt(2) ~ %s" (calc sqrt2 200)
printfn "e       ~ %s" (calc napier 200)
printfn "pi      ~ %s" (calc pi 200)
