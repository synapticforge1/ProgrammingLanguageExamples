// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let sortArray (a: int[]) =
    let mutable b = 0
    let mutable e = a.Length - 1
    while b <= e do
        let mutable nb = e
        let mutable ne = b
        for i in b .. e - 1 do
            if a.[i] > a.[i + 1] then
                let t = a.[i]
                a.[i] <- a.[i + 1]
                a.[i + 1] <- t
                ne <- i
        e <- ne
        let mutable i = e - 1
        while i >= b do
            if a.[i] > a.[i + 1] then
                let t = a.[i]
                a.[i] <- a.[i + 1]
                a.[i + 1] <- t
                nb <- i
            i <- i - 1
        b <- nb + 1

let show (a: int[]) = printfn "%s" (String.concat " " (Array.map string a))

let a = [| 7; 6; 5; 9; 8; 4; 3; 1; 2; 0 |]
show a
sortArray a
show a
