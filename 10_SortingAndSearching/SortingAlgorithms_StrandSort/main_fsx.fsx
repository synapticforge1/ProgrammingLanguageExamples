// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// merge two sorted lists
let strandSortRange (x: ResizeArray<int>) (y: ResizeArray<int>) =
    let o = ResizeArray<int>()
    let mutable i = 0
    let mutable j = 0
    while i < x.Count && j < y.Count do
        if x.[i] <= y.[j] then
            o.Add x.[i]
            i <- i + 1
        else
            o.Add y.[j]
            j <- j + 1
    while i < x.Count do
        o.Add x.[i]
        i <- i + 1
    while j < y.Count do
        o.Add y.[j]
        j <- j + 1
    o

// repeatedly pull an ascending strand out of the input and merge it into the result
let strandSort (a: int[]) =
    let mutable rem = ResizeArray<int>(a)
    let mutable res = ResizeArray<int>()
    while rem.Count > 0 do
        let sub = ResizeArray<int>([ rem.[0] ])
        let keep = ResizeArray<int>()
        for i in 1 .. rem.Count - 1 do
            if rem.[i] >= sub.[sub.Count - 1] then sub.Add rem.[i]
            else keep.Add rem.[i]
        rem <- keep
        res <- strandSortRange res sub
    res.CopyTo a

let a = [| 4; 65; 2; -31; 0; 99; 2; 83; 782; 1 |]
printfn "%s" (String.concat " " (Array.map string a))
strandSort a
printfn "%s" (String.concat " " (Array.map string a))
