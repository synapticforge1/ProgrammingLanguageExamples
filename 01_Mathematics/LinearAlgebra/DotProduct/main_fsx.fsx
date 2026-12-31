// Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let dotp (a: int list) (b: int list) =
    if a.Length <> b.Length then failwith "Vector sizes must match"
    List.zip a b |> List.sumBy (fun (x, y) -> x * y)

let a, b = [1; 3; -5], [4; -2; -1]
printfn "%d" (dotp a b)
