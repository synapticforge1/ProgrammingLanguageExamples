// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

let zeros m n : float[][] = Array.init m (fun _ -> Array.zeroCreate n)

let eye n =
    let a = zeros n n
    for i in 0 .. n - 1 do a.[i].[i] <- 1.0
    a

let matmul (a: float[][]) (b: float[][]) =
    let c = zeros a.Length b.[0].Length
    for i in 0 .. a.Length - 1 do
        for j in 0 .. b.[0].Length - 1 do
            for k in 0 .. b.Length - 1 do
                c.[i].[j] <- c.[i].[j] + a.[i].[k] * b.[k].[j]
    c

// H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
let makeHouseholder (a: float[]) =
    let mutable s = 0.0
    for x in a do s <- s + x * x
    let norm = sqrt s
    let d = a.[0] + (if a.[0] >= 0.0 then norm else -norm)
    let v = a |> Array.map (fun x -> x / d)
    v.[0] <- 1.0
    let mutable vv = 0.0
    for x in v do vv <- vv + x * x
    let h = eye a.Length
    for i in 0 .. a.Length - 1 do
        for j in 0 .. a.Length - 1 do
            h.[i].[j] <- h.[i].[j] - (2.0 / vv) * v.[i] * v.[j]
    h

let qr (a0: float[][]) =
    let m = a0.Length
    let n = a0.[0].Length
    let mutable a = a0
    let mutable q = eye m
    for i in 0 .. n - (if m = n then 1 else 0) - 1 do
        let h = eye m
        let sub = makeHouseholder (Array.init (m - i) (fun r -> a.[i + r].[i]))
        for r in 0 .. m - i - 1 do
            for c in 0 .. m - i - 1 do
                h.[i + r].[i + c] <- sub.[r].[c]
        q <- matmul q h
        a <- matmul h a
    q, a

let lsqr (a: float[][]) (b: float[]) =
    let q, r = qr a
    let n = r.[0].Length
    let qtb =
        Array.init n (fun i ->
            let mutable s = 0.0
            for k in 0 .. q.Length - 1 do s <- s + q.[k].[i] * b.[k]
            s)
    let x = Array.zeroCreate<float> n
    for i in n - 1 .. -1 .. 0 do
        let mutable s = 0.0
        for j in i + 1 .. n - 1 do s <- s + r.[i].[j] * x.[j]
        x.[i] <- (qtb.[i] - s) / r.[i].[i]
    x

let polyfit (x: float[]) (y: float[]) n =
    let a = zeros x.Length (n + 1)
    for i in 0 .. x.Length - 1 do
        let mutable p = 1.0
        for j in 0 .. n do
            a.[i].[j] <- p
            p <- p * x.[i]
    lsqr a y

// Python repr of round(x, 6); -0.0 shows as 0.0
let fmt (x: float) =
    let mutable s = x.ToString("F6", CultureInfo.InvariantCulture)
    while s.EndsWith("0") && not (s.EndsWith(".0")) do
        s <- s.Substring(0, s.Length - 1)
    if s = "-0.0" then "0.0" else s

let show (m: float[][]) =
    for row in m do
        printfn "[%s]" (String.Join(" ", row |> Array.map fmt))

let A = [| [| 12.0; -51.0; 4.0 |]; [| 6.0; 167.0; -68.0 |]; [| -4.0; 24.0; -41.0 |] |]
let Q, R = qr A
printfn "q:"
show Q
printfn "r:"
show R

let xs = [| 0.0; 1.0; 2.0; 3.0; 4.0; 5.0; 6.0; 7.0; 8.0; 9.0; 10.0 |]
let ys = [| 1.0; 6.0; 17.0; 34.0; 57.0; 86.0; 121.0; 162.0; 209.0; 262.0; 321.0 |]
printfn "\npolyfit:"
show [| polyfit xs ys 2 |]
