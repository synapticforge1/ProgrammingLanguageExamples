// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Numerics

let isqrt (x: bigint) : bigint =
    if x < 0I then failwith "Argument cannot be negative"
    let mutable q = 1I
    while q <= x do
        q <- q <<< 2
    let mutable z = x
    let mutable r = 0I
    while q > 1I do
        q <- q >>> 2
        let t = z - r - q
        r <- r >>> 1
        if t >= 0I then
            z <- t
            r <- r + q
    r

let commatize (n: bigint) =
    let s = n.ToString()
    let sb = System.Text.StringBuilder()
    for i in 0 .. s.Length - 1 do
        if i > 0 && (s.Length - i) % 3 = 0 then sb.Append(',') |> ignore
        sb.Append(s.[i]) |> ignore
    sb.ToString()

Console.OutputEncoding <- System.Text.UTF8Encoding(false)
printfn "The integer square root of integers from 0 to 65 are:"
let line = System.Text.StringBuilder()
for i in 0 .. 65 do
    line.Append(isqrt (bigint i)).Append(' ') |> ignore
printfn "%s" (line.ToString())

printfn "\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:"
printfn "power                                    7 ^ power                                                 integer square root"
printfn "----- --------------------------------------------------------------------------------- -----------------------------------------"
let mutable pow7 = 7I
for i in 1 .. 2 .. 73 do
    printfn "%2d %84s   %41s" i (commatize pow7) (commatize (isqrt pow7))
    pow7 <- pow7 * 49I
