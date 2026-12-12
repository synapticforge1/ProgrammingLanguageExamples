// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let shellSort (a: int[]) =
    let mutable h = a.Length / 2
    while h > 0 do
        for i in h .. a.Length - 1 do
            let t = a.[i]
            let mutable j = i
            while j >= h && a.[j - h] > t do
                a.[j] <- a.[j - h]
                j <- j - h
            a.[j] <- t
        h <- h / 2

let a = [| 4; 65; 2; -31; 0; 99; 2; 83; 782; 1 |]
printfn "%s" (String.concat " " (Array.map string a))
shellSort a
printfn "%s" (String.concat " " (Array.map string a))
