// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let rec qsort = function
    hd :: tl ->
        let less, greater = List.partition ((>=) hd) tl
        List.concat [qsort less; [hd]; qsort greater]
    | _ -> []

let show (xs: int list) = printfn "%s" (String.concat " " (List.map string xs))

let items = [4; 65; 2; -31; 0; 99; 2; 83; 782; 1]
show items
show (qsort items)
