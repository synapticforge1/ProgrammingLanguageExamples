// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// LSD radix sort (base 10); values are offset by the minimum so negatives work.
let radixSort (a: int[]) =
    let mn = Array.min a
    let mx = Array.max a
    let mutable e = 1L
    while int64 (mx - mn) / e > 0L do
        let buckets = Array.init 10 (fun _ -> ResizeArray<int>())
        for x in a do
            buckets.[int ((int64 (x - mn) / e) % 10L)].Add x
        let mutable k = 0
        for b in buckets do
            for x in b do
                a.[k] <- x
                k <- k + 1
        e <- e * 10L

let a = [| 4; 65; 2; -31; 0; 99; 2; 83; 782; 1 |]
printfn "%s" (String.concat " " (Array.map string a))
radixSort a
printfn "%s" (String.concat " " (Array.map string a))
