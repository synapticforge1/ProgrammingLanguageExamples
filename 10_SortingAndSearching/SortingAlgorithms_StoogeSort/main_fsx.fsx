// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let rec stoogeSortRange (a: int[]) i j =
    if a.[j] < a.[i] then
        let t = a.[i]
        a.[i] <- a.[j]
        a.[j] <- t
    if j - i > 1 then
        let t = (j - i + 1) / 3
        stoogeSortRange a i (j - t)
        stoogeSortRange a (i + t) j
        stoogeSortRange a i (j - t)

let stoogeSort (a: int[]) = stoogeSortRange a 0 (a.Length - 1)

let a = [| 4; 65; 2; -31; 0; 99; 2; 83; 782; 1 |]
printfn "%s" (String.concat " " (Array.map string a))
stoogeSort a
printfn "%s" (String.concat " " (Array.map string a))
