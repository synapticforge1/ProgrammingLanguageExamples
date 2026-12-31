// Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The matrices print like main_py.py (whole numbers after rounding).
open System

type Matrix = float[,]

let rows (m: Matrix) = Array2D.length1 m
let cols (m: Matrix) = Array2D.length2 m

let add (a: Matrix) (b: Matrix) : Matrix =
    if rows a <> rows b || cols a <> cols b then failwith "Matrices must have the same dimensions."
    Array2D.init (rows a) (cols a) (fun i j -> a.[i, j] + b.[i, j])

let sub (a: Matrix) (b: Matrix) : Matrix =
    if rows a <> rows b || cols a <> cols b then failwith "Matrices must have the same dimensions."
    Array2D.init (rows a) (cols a) (fun i j -> a.[i, j] - b.[i, j])

let mul (a: Matrix) (b: Matrix) : Matrix =
    if cols a <> rows b then failwith "Cannot multiply these matrices."
    let c = Array2D.zeroCreate<float> (rows a) (cols b)
    for i in 0 .. rows a - 1 do
        for j in 0 .. cols b - 1 do
            let mutable sum = 0.0
            for k in 0 .. rows b - 1 do
                sum <- sum + a.[i, k] * b.[k, j]
            c.[i, j] <- sum
    c

// Prints like Python: [[19, 22], [43, 50]]; every value is rounded to a whole number.
let toText (m: Matrix) : string =
    let rowTexts =
        [ for i in 0 .. rows m - 1 ->
            "[" + String.Join(", ", [ for j in 0 .. cols m - 1 -> string (int64 (Math.Round m.[i, j])) ]) + "]" ]
    "[" + String.Join(", ", rowTexts) + "]"

// Quarter k (0..3: top-left, top-right, bottom-left, bottom-right).
let quarter (m: Matrix) (k: int) : Matrix =
    let h = rows m / 2
    let r0 = (k / 2) * h
    let c0 = (k % 2) * h
    Array2D.init h h (fun i j -> m.[r0 + i, c0 + j])

let fromQuarters (q: Matrix[]) : Matrix =
    let h = rows q.[0]
    let m = Array2D.zeroCreate<float> (2 * h) (2 * h)
    for k in 0 .. 3 do
        let r0 = (k / 2) * h
        let c0 = (k % 2) * h
        for i in 0 .. h - 1 do
            for j in 0 .. h - 1 do
                m.[r0 + i, c0 + j] <- q.[k].[i, j]
    m

let rec strassen (a: Matrix) (b: Matrix) : Matrix =
    if rows a <> cols a || rows b <> cols b || rows a <> rows b then failwith "Matrices must be square and of equal size."
    if rows a = 0 || (rows a &&& (rows a - 1)) <> 0 then failwith "Size of matrices must be a power of two."
    if rows a = 1 then mul a b
    else
        let qa = Array.init 4 (quarter a)
        let qb = Array.init 4 (quarter b)
        let p1 = strassen (sub qa.[1] qa.[3]) (add qb.[2] qb.[3])
        let p2 = strassen (add qa.[0] qa.[3]) (add qb.[0] qb.[3])
        let p3 = strassen (sub qa.[0] qa.[2]) (add qb.[0] qb.[1])
        let p4 = strassen (add qa.[0] qa.[1]) qb.[3]
        let p5 = strassen qa.[0] (sub qb.[1] qb.[3])
        let p6 = strassen qa.[3] (sub qb.[2] qb.[0])
        let p7 = strassen (add qa.[2] qa.[3]) qb.[0]
        let q =
            [| add (sub (add p1 p2) p4) p6
               add p4 p5
               add p6 p7
               sub (add (sub p2 p3) p5) p7 |]
        fromQuarters q

let a = array2D [ [ 1.0; 2.0 ]; [ 3.0; 4.0 ] ]
let b = array2D [ [ 5.0; 6.0 ]; [ 7.0; 8.0 ] ]
let c = array2D [ [ 1.0; 1.0; 1.0; 1.0 ]; [ 2.0; 4.0; 8.0; 16.0 ]; [ 3.0; 9.0; 27.0; 81.0 ]; [ 4.0; 16.0; 64.0; 256.0 ] ]
let d =
    array2D [ [ 4.0; -3.0; 4.0 / 3.0; -1.0 / 4.0 ]
              [ -13.0 / 3.0; 19.0 / 4.0; -7.0 / 3.0; 11.0 / 24.0 ]
              [ 3.0 / 2.0; -2.0; 7.0 / 6.0; -1.0 / 4.0 ]
              [ -1.0 / 6.0; 1.0 / 4.0; -1.0 / 6.0; 1.0 / 24.0 ] ]
let e = array2D [ [ 1.0; 2.0; 3.0; 4.0 ]; [ 5.0; 6.0; 7.0; 8.0 ]; [ 9.0; 10.0; 11.0; 12.0 ]; [ 13.0; 14.0; 15.0; 16.0 ] ]
let f = array2D [ [ 1.0; 0.0; 0.0; 0.0 ]; [ 0.0; 1.0; 0.0; 0.0 ]; [ 0.0; 0.0; 1.0; 0.0 ]; [ 0.0; 0.0; 0.0; 1.0 ] ]

Console.OutputEncoding <- Text.UTF8Encoding(false)
printfn "Naive matrix multiplication:"
printfn "  a * b = %s" (toText (mul a b))
printfn "  c * d = %s" (toText (mul c d))
printfn "  e * f = %s" (toText (mul e f))
printfn "Strassen's matrix multiplication:"
printfn "  a * b = %s" (toText (strassen a b))
printfn "  c * d = %s" (toText (strassen c d))
printfn "  e * f = %s" (toText (strassen e f))
