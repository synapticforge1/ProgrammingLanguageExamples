// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let arg = [| 1; 2; 3; 4 |]
let sum = Array.sum arg
let prod = Array.fold (fun acc x -> acc * x) 1 arg
printfn "%d" sum
printfn "%d" prod
