// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
open System
open System.Globalization

// each value rounded to 14 significant digits (D74): "E13" rounds the exact value, ties to even; "R" gives the shortest form; ".0" on a whole number
let fmt (x: float) =
    let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

// Lower Upper Decomposition (in place); None for a singular matrix
let ludcmp (A: float[][]) : int[] option =
    let n = A.Length
    let idx = Array.zeroCreate<int> n // Output vector with row permutations from partial pivoting
    let vv = Array.zeroCreate<float> n // Scaling information
    let mutable singular = false
    for i in 0 .. n - 1 do
        let mutable max = 0.0
        for j in 0 .. n - 1 do
            let temp = abs A.[i].[j]
            if temp > max then max <- temp
        if max = 0.0 then singular <- true
        else vv.[i] <- 1.0 / max // Scaling
    if singular then None
    else
        let tiny = 1e-20 // in case pivot element is zero
        let mutable i = 0
        let mutable fin = false
        while not fin do
            for j in 0 .. i - 1 do
                let mutable sum = A.[j].[i]
                for k in 0 .. j - 1 do sum <- sum - A.[j].[k] * A.[k].[i]
                A.[j].[i] <- sum
            let mutable jmax = 0
            let mutable max = 0.0
            for j in i .. n - 1 do
                let mutable sum = A.[j].[i]
                for k in 0 .. i - 1 do sum <- sum - A.[j].[k] * A.[k].[i]
                A.[j].[i] <- sum
                let temp = vv.[j] * abs sum
                if temp >= max then
                    max <- temp
                    jmax <- j
            if i <= jmax then
                for j in 0 .. n - 1 do
                    let temp = A.[jmax].[j]
                    A.[jmax].[j] <- A.[i].[j]
                    A.[i].[j] <- temp
                vv.[jmax] <- vv.[i]
            idx.[i] <- jmax
            if i = n - 1 then fin <- true
            else
                let mutable t = A.[i].[i]
                if t = 0.0 then
                    t <- tiny
                    A.[i].[i] <- t
                t <- 1.0 / t
                for j in i + 1 .. n - 1 do A.[j].[i] <- A.[j].[i] * t
                i <- i + 1
        Some idx

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
let lubksb (A: float[][]) (idx: int[]) (b: float[]) =
    let n = idx.Length
    let mutable ii = -1
    for i in 0 .. n - 1 do
        let ix = idx.[i]
        let mutable sum = b.[ix]
        b.[ix] <- b.[i]
        if ii > -1 then
            for j in ii .. i - 1 do sum <- sum - A.[i].[j] * b.[j]
        elif sum <> 0.0 then
            ii <- i
        b.[i] <- sum
    for i in n - 1 .. -1 .. 0 do
        let mutable sum = b.[i]
        for j in i + 1 .. n - 1 do sum <- sum - A.[i].[j] * b.[j]
        b.[i] <- sum / A.[i].[i]

let A =
    [| [| 1.00; 0.00; 0.00; 0.00; 0.00; 0.00 |]
       [| 1.00; 0.63; 0.39; 0.25; 0.16; 0.10 |]
       [| 1.00; 1.26; 1.58; 1.98; 2.49; 3.13 |]
       [| 1.00; 1.88; 3.55; 6.70; 12.62; 23.80 |]
       [| 1.00; 2.51; 6.32; 15.88; 39.90; 100.28 |]
       [| 1.00; 3.14; 9.87; 31.01; 97.41; 306.02 |] |]
let b = [| -0.01; 0.61; 0.91; 0.99; 0.60; 0.02 |]
match ludcmp A with
| Some idx ->
    lubksb A idx b
    printfn "[%s]" (String.Join(", ", b |> Array.map fmt))
| None -> ()
