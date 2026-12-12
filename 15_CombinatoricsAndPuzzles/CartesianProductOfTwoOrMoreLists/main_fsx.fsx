// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
//Nigel Galloway August 14th., 2018
let cP ng=Seq.foldBack(fun n g->[for n' in n do for g' in g do yield n'::g']) ng [[]]

let show (l: int list) = "[" + String.concat ", " (List.map string l) + "]"

let cases : int list list list = [
    [[1; 2]; [3; 4]]
    [[3; 4]; [1; 2]]
    [[1; 2]; []]
    [[]; [1; 2]]
    [[1776; 1789]; [7; 12]; [4; 14; 23]; [0; 1]]
    [[1; 2; 3]; [30]; [500; 100]]
    [[1; 2; 3]; []; [500; 100]]
]

for c in cases do
    printfn "%s" (c |> List.map show |> String.concat " x ")
    printfn "[%s]" (cP c |> List.map show |> String.concat ", ")
    printfn ""
