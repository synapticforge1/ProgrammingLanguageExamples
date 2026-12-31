// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

// each value rounded to 14 significant digits (D74): "E13" rounds the exact value, ties to even; "R" gives the shortest form; ".0" on a whole number
let fmt (x: float) =
    let s = Double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture).ToString("R", CultureInfo.InvariantCulture)
    if s.Contains "." || s.Contains "E" then s else s + ".0"

let johnsonTrotter (n: int) =
    let p = Array.init n id // permutation
    let q = Array.init n id // inverse permutation
    let d = Array.create n -1 // direction = 1 or -1
    let sign = ref 1
    let perms = ResizeArray<int[]>()
    let signs = ResizeArray<int>()

    let rec permute (k: int) =
        if k >= n then
            perms.Add(Array.copy p)
            signs.Add(sign.Value)
            sign.Value <- -sign.Value
        else
            permute (k + 1)
            for _ in 0 .. k - 1 do
                let z = p.[q.[k] + d.[k]]
                p.[q.[k]] <- z
                p.[q.[k] + d.[k]] <- k
                q.[z] <- q.[k]
                q.[k] <- q.[k] + d.[k]
                permute (k + 1)
            d.[k] <- -d.[k]

    permute 0
    perms, signs

let determinant (m: float[][]) =
    let sigmas, signs = johnsonTrotter m.Length
    let mutable sum = 0.0
    for i in 0 .. sigmas.Count - 1 do
        let mutable prod = 1.0
        for j in 0 .. sigmas.[i].Length - 1 do
            prod <- prod * m.[j].[sigmas.[i].[j]]
        sum <- sum + float signs.[i] * prod
    sum

let cramer (m: float[][]) (d: float[]) =
    let divisor = determinant m
    let n = m.Length
    let numerators = Array.init n (fun _ -> Array.map Array.copy m)
    let v = Array.zeroCreate<float> n
    for i in 0 .. n - 1 do
        for j in 0 .. n - 1 do
            numerators.[i].[j].[i] <- d.[j]
    for i in 0 .. n - 1 do
        v.[i] <- determinant numerators.[i] / divisor
    v

let m = [| [| 2.0; -1.0; 5.0; 1.0 |]; [| 3.0; 2.0; 2.0; -6.0 |]; [| 1.0; 3.0; 3.0; -1.0 |]; [| 5.0; -2.0; -3.0; 3.0 |] |]
let d = [| -3.0; -32.0; -47.0; 49.0 |]
let r = cramer m d
printfn "w = %s, x = %s, y = %s, z = %s" (fmt r.[0]) (fmt r.[1]) (fmt r.[2]) (fmt r.[3])
