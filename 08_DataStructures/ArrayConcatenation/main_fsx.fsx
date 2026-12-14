// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let show (v : int[]) = "[" + (v |> Array.map string |> String.concat ", ") + "]"

let a = [|1; 2; 3; 4; 5|]
let b = [|6; 6; 6; 6; 6|]
let c = Array.append a b
printfn "%s ~ %s => %s" (show a) (show b) (show c)
