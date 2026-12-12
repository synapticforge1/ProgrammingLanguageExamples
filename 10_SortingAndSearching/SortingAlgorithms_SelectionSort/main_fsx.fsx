// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let rec ssort = function
    [] -> []
    | x::xs -> 
        let min, rest =
            List.fold (fun (min,acc) x ->
                             if x<min then (x, min::acc)
                             else (min, x::acc))
              (x, []) xs
        in min::ssort rest

let show (a: int list) = printfn "%s" (String.concat " " (List.map string a))

let a = [4; 65; 2; -31; 0; 99; 2; 83; 782; 1]
show a
show (ssort a)
