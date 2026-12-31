// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let sumOfSquares (l: seq<int>) = l |> Seq.sumBy (fun x -> x * x)

printfn "%d" (sumOfSquares [1; 2; 3; 4; 5])
printfn "%d" ([1; 2; 3; 4; 5] |> List.map (fun x -> x * x) |> List.sum)
printfn "%d" ([1; 2; 3; 4; 5] |> List.fold (fun s x -> s + x * x) 0)
printfn "%d" (sumOfSquares [])
