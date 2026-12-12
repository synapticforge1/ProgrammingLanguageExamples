// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let flip (a: int[]) (k: int) =
    let mutable lo = 0
    let mutable hi = k
    while lo < hi do
        let t = a.[lo]
        a.[lo] <- a.[hi]
        a.[hi] <- t
        lo <- lo + 1
        hi <- hi - 1

let pancakeSort (a: int[]) =
    for top in a.Length .. -1 .. 2 do
        let mutable mx = 0
        for i in 1 .. top - 1 do
            if a.[i] > a.[mx] then mx <- i
        if mx <> top - 1 then
            if mx > 0 then flip a mx
            flip a (top - 1)

let show (a: int[]) = printfn "%s" (String.concat " " (Array.map string a))

let a = [| 4; 65; 2; -31; 0; 99; 2; 83; 782; 1 |]
show a
pancakeSort a
show a
