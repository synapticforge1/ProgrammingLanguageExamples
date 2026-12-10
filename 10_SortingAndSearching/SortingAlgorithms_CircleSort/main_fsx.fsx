// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let rec circleSortR (arr: int[]) (lo0: int) (hi0: int) (swaps0: int) : int =
    if lo0 = hi0 then swaps0
    else
        let mutable lo = lo0
        let mutable hi = hi0
        let mutable swaps = swaps0
        let high = hi0
        let low = lo0
        let mid = (hi0 - lo0) / 2
        while lo < hi do
            if arr.[lo] > arr.[hi] then
                let t = arr.[lo]
                arr.[lo] <- arr.[hi]
                arr.[hi] <- t
                swaps <- swaps + 1
            lo <- lo + 1
            hi <- hi - 1
        if lo = hi && arr.[lo] > arr.[hi + 1] then
            let t = arr.[lo]
            arr.[lo] <- arr.[hi + 1]
            arr.[hi + 1] <- t
            swaps <- swaps + 1
        swaps <- circleSortR arr low (low + mid) swaps
        swaps <- circleSortR arr (low + mid + 1) high swaps
        swaps

let sortArray (arr: int[]) =
    if arr.Length > 0 then
        while circleSortR arr 0 (arr.Length - 1) 0 <> 0 do ()

let a = [| 5; -1; 101; -4; 0; 1; 8; 6; 2; 3 |]
printfn "%s" (String.concat " " (Array.map string a))
sortArray a
printfn "%s" (String.concat " " (Array.map string a))
