// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

let primeFactors (n0: uint64) : uint64 list =
    let factors = ResizeArray<uint64>()
    let mutable n = n0
    if n >= 2UL then
        let inc = [| 4UL; 2UL; 4UL; 2UL; 4UL; 6UL; 2UL; 6UL |]
        while n % 2UL = 0UL do
            factors.Add 2UL
            n <- n / 2UL
        while n % 3UL = 0UL do
            factors.Add 3UL
            n <- n / 3UL
        while n % 5UL = 0UL do
            factors.Add 5UL
            n <- n / 5UL
        let mutable k = 7UL
        let mutable i = 0
        while k * k <= n do
            if n % k = 0UL then
                factors.Add k
                n <- n / k
            else
                k <- k + inc.[i]
                i <- (i + 1) % 8
        if n > 1UL then factors.Add n
    List.ofSeq factors

let rec D (n: float) : float =
    if n < 0.0 then -(D(-n))
    elif n < 2.0 then 0.0
    else
        let factors =
            if n < 1e19 then primeFactors (uint64 n)
            else primeFactors (uint64 (n / 100.0)) @ [ 2UL; 2UL; 5UL; 5UL ]
        let length = List.length factors
        if length = 1 then 1.0
        elif length = 2 then float (factors.[0] + factors.[1])
        else
            let first = float factors.[0]
            let d = n / first
            D d * first + d

let ad = Array.init 200 (fun i -> int64 (D (float (i - 99))))
for n in 0 .. 199 do
    printf "%4d " ad.[n]
    if (n + 1) % 10 = 0 then printfn ""
printfn ""
let mutable pow = 1.0
for m in 1 .. 20 do
    pow <- pow * 10.0
    printfn "D(10^%2d) / 7 = %s" m ((D pow / 7.0).ToString("F0", CultureInfo.InvariantCulture))
