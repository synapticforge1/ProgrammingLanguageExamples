// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
let BubbleSort (lst : list<int>) = 
    let rec sort accum rev lst =
        match lst, rev with
        | [], true -> accum |> List.rev
        | [], false -> accum |> List.rev |> sort [] true
        | x::y::tail, _ when x > y -> sort (y::accum) false (x::tail)
        | head::tail, _ -> sort (head::accum) rev tail
    sort [] true lst

let show (lst : list<int>) = printfn "%s" (lst |> List.map string |> String.concat " ")

let data = [4; 65; 2; -31; 0; 99; 2; 83; 782; 1]
show data
show (BubbleSort data)
