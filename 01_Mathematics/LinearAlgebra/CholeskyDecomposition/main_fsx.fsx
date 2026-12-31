// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

let cholesky (a: float[][]) =
    let n = a.Length
    let ret = Array.init n (fun _ -> Array.zeroCreate<float> n)
    for r in 0 .. n - 1 do
        for c in 0 .. r do
            if c = r then
                let mutable sum = 0.0
                for i in 0 .. c - 1 do
                    sum <- sum + ret.[c].[i] * ret.[c].[i]
                ret.[c].[c] <- Math.Sqrt(a.[c].[c] - sum)
            else
                let mutable sum = 0.0
                for i in 0 .. c - 1 do
                    sum <- sum + ret.[r].[i] * ret.[c].[i]
                ret.[r].[c] <- (a.[r].[c] - sum) / ret.[c].[c]
    ret

let printMatrix (a: float[][]) =
    for row in a do
        printfn "%s" (String.Join(", ", row |> Array.map (fun x -> x.ToString("F5", CultureInfo.InvariantCulture).PadLeft(9))))

Console.OutputEncoding <- Text.UTF8Encoding(false)

let test1 = [| [| 25.0; 15.0; -5.0 |]; [| 15.0; 18.0; 0.0 |]; [| -5.0; 0.0; 11.0 |] |]
let test2 =
    [| [| 18.0; 22.0; 54.0; 42.0 |]
       [| 22.0; 70.0; 86.0; 62.0 |]
       [| 54.0; 86.0; 174.0; 134.0 |]
       [| 42.0; 62.0; 134.0; 106.0 |] |]

let chol1 = cholesky test1
let chol2 = cholesky test2

printfn "Test 1: "
printMatrix test1
printfn ""
printfn "Lower Cholesky 1: "
printMatrix chol1
printfn ""
printfn "Test 2: "
printMatrix test2
printfn ""
printfn "Lower Cholesky 2: "
printMatrix chol2
