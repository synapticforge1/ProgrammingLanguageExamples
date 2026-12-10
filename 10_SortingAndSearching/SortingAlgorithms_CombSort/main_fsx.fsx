// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let sortArray (a: int[]) =
    let n = a.Length
    let mutable gap = n
    let mutable swapped = true
    while gap > 1 || swapped do
        gap <- gap * 10 / 13
        if gap = 9 || gap = 10 then gap <- 11
        if gap < 1 then gap <- 1
        swapped <- false
        for i in 0 .. n - gap - 1 do
            let j = i + gap
            if a.[i] > a.[j] then
                let t = a.[i]
                a.[i] <- a.[j]
                a.[j] <- t
                swapped <- true

let show (a: int[]) = printfn "%s" (String.concat " " (Array.map string a))

let a = [| 4; 65; 2; -31; 0; 99; 2; 83; 782; 1 |]
show a
sortArray a
show a
