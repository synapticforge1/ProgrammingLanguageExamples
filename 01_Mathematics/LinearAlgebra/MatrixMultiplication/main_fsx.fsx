// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Transliterated from main_kt.kt (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

let matrixMultiply (a: float[][]) (b: float[][]) : float[][] =
    let rows1 = a.Length
    let cols1 = a.[0].Length
    let rows2 = b.Length
    let cols2 = b.[0].Length
    if cols1 <> rows2 then failwith "Matrix dimensions do not match for multiplication"
    let result = Array.init rows1 (fun _ -> Array.zeroCreate<float> cols2)
    for i in 0 .. rows1 - 1 do
        for j in 0 .. cols2 - 1 do
            for k in 0 .. rows2 - 1 do
                result.[i].[j] <- result.[i].[j] + a.[i].[k] * b.[k].[j]
    result

let printMatrix (m: float[][]) =
    for row in m do
        let cells = row |> Array.map (fun v -> v.ToString("F2", Globalization.CultureInfo.InvariantCulture).PadLeft(8))
        printfn "[%s]" (String.Join(", ", cells))

let m1 =
    [| [| -1.0;  1.0;  4.0 |]
       [|  6.0; -4.0;  2.0 |]
       [| -3.0;  5.0;  0.0 |]
       [|  3.0;  7.0; -2.0 |] |]

let m2 =
    [| [| -1.0;  1.0;  4.0;  8.0 |]
       [|  6.0;  9.0; 10.0;  2.0 |]
       [| 11.0; -4.0;  5.0; -3.0 |] |]

printMatrix (matrixMultiply m1 m2)
