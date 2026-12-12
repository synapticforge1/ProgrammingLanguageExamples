// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

// (m items chosen from n items, the rest)
let rec choose (xs: int list) (n: int) (m: int) : (int list * int list) list =
    if m = 0 then [ ([], xs) ]
    elif n = m then [ (xs, []) ]
    else
        let first = List.head xs
        let tail = List.tail xs
        [ for (x, y) in choose tail (n - 1) (m - 1) -> (first :: x, y) ]
        @ [ for (x, y) in choose tail (n - 1) m -> (x, first :: y) ]

let partitions (xs: int list) : int list list list =
    let rec go (s: int list) (n: int) (ys: int list) : int list list list =
        match ys with
        | [] -> [ [] ]
        | y :: rest ->
            [ for (l, remaining) in choose s n y do
                for r in go remaining (n - y) rest -> l :: r ]
    let n = List.sum xs
    go [ 1 .. n ] n xs

let showList (xs: int list) = "[" + String.Join(", ", xs) + "]"

printfn "Tests of the partitions function:"
for sizes in [ [ 2; 0; 2 ]; [ 1; 1; 1 ] ] do
    printfn ""
    printfn "partitions(%s) -> " (showList sizes)
    printfn ""
    for p in partitions sizes do
        printfn "    [%s]" (String.Join(", ", p |> List.map showList))
