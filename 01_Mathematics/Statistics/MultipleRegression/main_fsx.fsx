// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Transliterated from main_rs.rs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
open System.Globalization

let matrixMultiply (a: float[][]) (b: float[][]) =
    let result = Array.init a.Length (fun _ -> Array.zeroCreate<float> b.[0].Length)
    for i in 0 .. a.Length - 1 do
        for j in 0 .. b.[0].Length - 1 do
            for k in 0 .. b.Length - 1 do
                result.[i].[j] <- result.[i].[j] + a.[i].[k] * b.[k].[j]
    result

let inverse (matrix: float[][]) =
    let n = matrix.Length
    let augmented = matrix |> Array.mapi (fun i row -> Array.append row (Array.init n (fun j -> if i = j then 1.0 else 0.0)))

    // Gaussian elimination
    for i in 0 .. n - 1 do
        let maxRow = seq { i .. n - 1 } |> Seq.maxBy (fun k -> abs augmented.[k].[i])
        let row = augmented.[i]
        augmented.[i] <- augmented.[maxRow]
        augmented.[maxRow] <- row

        for k in i + 1 .. n - 1 do
            let factor = augmented.[k].[i] / augmented.[i].[i]
            for j in i .. 2 * n - 1 do
                augmented.[k].[j] <- augmented.[k].[j] - factor * augmented.[i].[j]

    // Back substitution
    for i in n - 1 .. -1 .. 0 do
        for j in i - 1 .. -1 .. 0 do
            let factor = augmented.[j].[i] / augmented.[i].[i]
            for k in 2 * n - 1 .. -1 .. i do
                augmented.[j].[k] <- augmented.[j].[k] - factor * augmented.[i].[k]
        let divisor = augmented.[i].[i]
        for j in 2 * n - 1 .. -1 .. i do
            augmented.[i].[j] <- augmented.[i].[j] / divisor

    augmented |> Array.map (Array.skip n)

let height = [| 1.47; 1.50; 1.52; 1.55; 1.57; 1.60; 1.63; 1.65; 1.68; 1.70; 1.73; 1.75; 1.78; 1.80; 1.83 |]
let weight = [| 52.21; 53.12; 54.48; 55.84; 57.20; 58.57; 59.93; 61.29; 63.11; 64.47; 66.28; 68.10; 69.92; 72.19; 74.46 |]

// X matrix: [1.0, h, h^2]
let x = height |> Array.map (fun h -> [| 1.0; h; h * h |])
// y matrix: [w]
let y = weight |> Array.map Array.singleton

let xt = Array.transpose x
let xtx = matrixMultiply xt x
let xtxInv = inverse xtx
let xtxInvXt = matrixMultiply xtxInv xt
let result = matrixMultiply xtxInvXt y

// Note (.NET): number formats follow the system's language (0,500 on a German one), so the invariant culture fixes the decimal point.
let text = result |> Array.concat |> Array.map (fun b -> b.ToString("F4", CultureInfo.InvariantCulture))
printfn "[%s]" (String.concat " " text)
