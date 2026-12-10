// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let sortArray (a: int[]) =
    let mutable lo = 0
    let mutable hi = a.Length - 1
    let mutable swapped = true
    while swapped do
        swapped <- false
        for i in lo .. hi - 1 do
            if a.[i] > a.[i + 1] then
                let t = a.[i]
                a.[i] <- a.[i + 1]
                a.[i + 1] <- t
                swapped <- true
        if swapped then
            swapped <- false
            hi <- hi - 1
            for i in hi - 1 .. -1 .. lo do
                if a.[i] > a.[i + 1] then
                    let t = a.[i]
                    a.[i] <- a.[i + 1]
                    a.[i + 1] <- t
                    swapped <- true
            lo <- lo + 1

let show (a: int[]) = printfn "%s" (a |> Array.map string |> String.concat " ")

let a = [| 4; 65; 2; -31; 0; 99; 2; 83; 782; 1 |]
show a
sortArray a
show a
