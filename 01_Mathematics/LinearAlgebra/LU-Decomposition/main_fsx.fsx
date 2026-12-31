// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

let zeros (r: int) (c: int) : float[][] = Array.init r (fun _ -> Array.zeroCreate<float> c)

let matrixMultiply (a: float[][]) (b: float[][]) =
    let rows1, cols1 = a.Length, a.[0].Length
    let rows2, cols2 = b.Length, b.[0].Length
    if cols1 <> rows2 then failwith "Matrix dimensions do not match for multiplication"
    let result = zeros rows1 cols2
    for i in 0 .. rows1 - 1 do
        for j in 0 .. cols2 - 1 do
            for k in 0 .. rows2 - 1 do
                result.[i].[j] <- result.[i].[j] + a.[i].[k] * b.[k].[j]
    result

let pivotize (m: float[][]) =
    let n = m.Length
    let im = zeros n n
    for i in 0 .. n - 1 do im.[i].[i] <- 1.0
    for i in 0 .. n - 1 do
        let mutable maxVal = m.[i].[i]
        let mutable row = i
        for j in i .. n - 1 do
            if m.[j].[i] > maxVal then
                maxVal <- m.[j].[i]
                row <- j
        if i <> row then
            let t = im.[i]
            im.[i] <- im.[row]
            im.[row] <- t
    im

let lu (a: float[][]) =
    let n = a.Length
    let l = zeros n n
    let u = zeros n n
    let p = pivotize a
    let a2 = matrixMultiply p a
    for j in 0 .. n - 1 do
        l.[j].[j] <- 1.0
        for i in 0 .. j do
            let mutable s1 = 0.0
            for k in 0 .. i - 1 do s1 <- s1 + u.[k].[j] * l.[i].[k]
            u.[i].[j] <- a2.[i].[j] - s1
        for i in j .. n - 1 do
            let mutable s2 = 0.0
            for k in 0 .. j - 1 do s2 <- s2 + u.[k].[j] * l.[i].[k]
            l.[i].[j] <- (a2.[i].[j] - s2) / u.[j].[j]
    l, u, p

// the title, then each row as "[ a  b  c ]" with every value fixed to prec decimals and right-aligned to width
let printMatrix (title: string) (m: float[][]) (width: int) (prec: int) =
    printfn ""
    printfn "%s" title
    for row in m do
        let cells = row |> Array.map (fun x -> x.ToString("F" + string prec, CultureInfo.InvariantCulture).PadLeft(width))
        printfn "[ %s ]" (String.Join("  ", cells))

let a1 = [| [| 1.0; 3.0; 5.0 |]; [| 2.0; 4.0; 7.0 |]; [| 1.0; 1.0; 0.0 |] |]
let l1, u1, p1 = lu a1
printfn "EXAMPLE 1:-"
printMatrix "A:" a1 1 0
printMatrix "L:" l1 7 5
printMatrix "U:" u1 8 5
printMatrix "P:" p1 1 0

let a2 = [| [| 11.0; 9.0; 24.0; 2.0 |]; [| 1.0; 5.0; 2.0; 6.0 |]; [| 3.0; 17.0; 18.0; 1.0 |]; [| 2.0; 5.0; 7.0; 1.0 |] |]
let l2, u2, p2 = lu a2
printfn ""
printfn "EXAMPLE 2:-"
printMatrix "A:" a2 2 0
printMatrix "L:" l2 7 5
printMatrix "U:" u2 8 5
printMatrix "P:" p2 1 0
