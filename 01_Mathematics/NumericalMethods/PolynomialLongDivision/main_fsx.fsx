// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

let rec degree (poly: ResizeArray<float>) =
    if poly.Count > 0 && poly.[poly.Count - 1] = 0.0 then
        poly.RemoveAt(poly.Count - 1) // normalize
        degree poly
    else poly.Count - 1

let polyDiv (n: float list) (d: float list) =
    let D = ResizeArray d
    let mutable N = ResizeArray n
    let dD = degree D
    let mutable dN = degree N
    if dD < 0 then raise (DivideByZeroException())
    if dN >= dD then
        let q = Array.zeroCreate<float> dN
        while dN >= dD do
            let shifted = Seq.append (Seq.replicate (dN - dD) 0.0) D
            let mult = N.[N.Count - 1] / Seq.last shifted
            q.[dN - dD] <- mult
            let scaled = shifted |> Seq.map (fun coeff -> coeff * mult)
            N <- ResizeArray(Seq.map2 (-) N scaled)
            dN <- degree N
        List.ofArray q, List.ofSeq N
    else [ 0.0 ], List.ofSeq N

// the results as a list: %g form, with ".0" on a whole number
let show (poly: float list) =
    let item (x: float) = if x = Math.Truncate x then sprintf "%.1f" x else sprintf "%.14g" x
    "[" + String.Join(", ", List.map item poly) + "]"

let N = [ -42; 0; -12; 1 ]
let D = [ -3; 1; 0; 0 ]
let ints (poly: int list) = "[" + String.Join(", ", poly) + "]"
printfn "POLYNOMIAL LONG DIVISION"
printfn "  %s / %s =" (ints N) (ints D)
let q, r = polyDiv (List.map float N) (List.map float D)
printfn " %s remainder %s" (show q) (show r)
