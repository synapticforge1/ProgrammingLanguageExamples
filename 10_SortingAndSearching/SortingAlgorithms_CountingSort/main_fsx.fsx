// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let countingSort (a: int[]) =
    let lo = Array.min a
    let hi = Array.max a
    let count = Array.zeroCreate<int> (hi - lo + 1)
    for v in a do
        count.[v - lo] <- count.[v - lo] + 1
    let mutable z = 0
    for v in lo .. hi do
        for _ in 1 .. count.[v - lo] do
            a.[z] <- v
            z <- z + 1

let show (a: int[]) = printfn "%s" (a |> Array.map string |> String.concat " ")

let data = [| 4; 65; 2; -31; 0; 99; 2; 83; 782; 1 |]
show data
countingSort data
show data
