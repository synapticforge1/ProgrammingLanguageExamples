// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Whole-number results print with "F1", as Python prints these floats.
open System
open System.Globalization

let johnsonTrotter (n: int) =
    let p = Array.init n id  // permutation
    let q = Array.init n id  // inverse permutation
    let d = Array.create n -1  // direction = 1 or -1
    let mutable sign = 1
    let perms = ResizeArray<int[]>()
    let signs = ResizeArray<int>()

    let rec permute k =
        if k >= n then
            perms.Add(Array.copy p)
            signs.Add sign
            sign <- sign * -1
        else
            permute (k + 1)
            for _ in 0 .. k - 1 do
                let z = p.[q.[k] + d.[k]]
                p.[q.[k]] <- z
                p.[q.[k] + d.[k]] <- k
                q.[z] <- q.[k]
                q.[k] <- q.[k] + d.[k]
                permute (k + 1)
            d.[k] <- d.[k] * -1

    permute 0
    perms, signs

let determinant (m: float[][]) =
    let sigmas, signs = johnsonTrotter m.Length
    let mutable sum = 0.0
    for i in 0 .. sigmas.Count - 1 do
        let mutable prod = 1.0
        sigmas.[i] |> Array.iteri (fun j s -> prod <- prod * m.[j].[s])
        sum <- sum + float signs.[i] * prod
    sum

let permanent (m: float[][]) =
    let sigmas, _ = johnsonTrotter m.Length
    let mutable sum = 0.0
    for sigma in sigmas do
        let mutable prod = 1.0
        sigma |> Array.iteri (fun i s -> prod <- prod * m.[i].[s])
        sum <- sum + prod
    sum

let fmt (x: float) = x.ToString("F1", CultureInfo.InvariantCulture)

let matrices =
    [ [| [| 1.0 |] |]
      [| [| 1.0; 2.0 |]; [| 3.0; 4.0 |] |]
      [| [| 2.0; 9.0; 4.0 |]; [| 7.0; 5.0; 3.0 |]; [| 6.0; 1.0; 8.0 |] |]
      [| [| 1.0; 2.0; 3.0; 4.0 |]; [| 4.0; 5.0; 6.0; 7.0 |]; [| 7.0; 8.0; 9.0; 10.0 |]; [| 10.0; 11.0; 12.0; 13.0 |] |] ]
for m in matrices do
    printfn "m%d -> " m.Length
    printfn "  determinant = %s" (fmt (determinant m))
    printfn "  permanent   = %s\n" (fmt (permanent m))
