// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Transliterated from main_v.v (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// solve returns x with a * x = b (a square, non-singular), using
// Gaussian elimination with partial pivoting.
let solve (a: float[][]) (b: float[]) =
    let n = b.Length
    let m = Array.map Array.copy a
    let x = Array.copy b
    for col in 0 .. n - 1 do
        let mutable piv = col
        for r in col + 1 .. n - 1 do
            if abs m.[r].[col] > abs m.[piv].[col] then piv <- r
        if piv <> col then
            let row = m.[col]
            m.[col] <- m.[piv]
            m.[piv] <- row
            let t = x.[col]
            x.[col] <- x.[piv]
            x.[piv] <- t
        for r in col + 1 .. n - 1 do
            let factor = m.[r].[col] / m.[col].[col]
            for c in col .. n - 1 do
                m.[r].[c] <- m.[r].[c] - factor * m.[col].[c]
            x.[r] <- x.[r] - factor * x.[col]
    let out = Array.zeroCreate<float> n
    for i in n - 1 .. -1 .. 0 do
        let mutable s = x.[i]
        for c in i + 1 .. n - 1 do s <- s - m.[i].[c] * out.[c]
        out.[i] <- s / m.[i].[i]
    out

// polyfit returns the coefficients (highest degree first) of the
// polynomial of that degree minimising the squared error on (xs, ys).
let polyfit (xs: float[]) (ys: float[]) degree =
    let m = degree + 1
    // Powers of x, computed once: xp.[k].[i] = xs.[i]^k.
    let xp = Array.init (2 * degree + 1) (fun _ -> Array.create xs.Length 1.0)
    for k in 1 .. 2 * degree do
        for i in 0 .. xs.Length - 1 do xp.[k].[i] <- xp.[k - 1].[i] * xs.[i]
    // Normal equations: a.[p].[q] = sum_i x_i^(p+q), b.[p] = sum_i y_i x_i^p.
    let a = Array.init m (fun p -> Array.init m (fun q -> Array.sum xp.[p + q]))
    let b = Array.init m (fun p -> Array.fold2 (fun s y v -> s + y * v) 0.0 ys xp.[p])
    solve a b |> Array.rev // solve gives ascending powers

let xs = [| 0.0; 1.0; 2.0; 3.0; 4.0; 5.0; 6.0; 7.0; 8.0; 9.0; 10.0 |]
let ys = [| 1.0; 6.0; 17.0; 34.0; 57.0; 86.0; 121.0; 162.0; 209.0; 262.0; 321.0 |]
let s = polyfit xs ys 2 |> Array.map (fun c -> c.ToString("F1", CultureInfo.InvariantCulture))
printfn "Coefficients (High to Low): [%s]" (String.Join(", ", s))
printfn "Equation: %sx^2 + %sx + %s" s.[0] s.[1] s.[2]
