// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let show (nums: int[]) =
    printfn "%s" (nums |> Array.map string |> String.concat " ")

let nums = [| 2; 4; 3; 1; 2 |]
show nums
Array.sortInPlace nums
show nums
