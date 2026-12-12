// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let swap (a: int[]) i j =
    let t = a.[i]
    a.[i] <- a.[j]
    a.[j] <- t

let reverseFrom (a: int[]) lo hi =
    let mutable l = lo
    let mutable h = hi
    while l < h do
        swap a l h
        l <- l + 1
        h <- h - 1

// Advance a to its next permutation in lexicographic order; the last one wraps to the first.
let nextPermutation (a: int[]) =
    let n = a.Length
    let mutable i = n - 2
    while i >= 0 && a.[i] >= a.[i + 1] do
        i <- i - 1
    if i < 0 then
        reverseFrom a 0 (n - 1)
    else
        let mutable j = n - 1
        while a.[j] <= a.[i] do
            j <- j - 1
        swap a i j
        reverseFrom a (i + 1) (n - 1)

let inOrder (a: int[]) =
    let mutable ok = true
    for i in 1 .. a.Length - 1 do
        if a.[i - 1] > a.[i] then ok <- false
    ok

let permutationSort (a: int[]) =
    while not (inOrder a) do
        nextPermutation a

let show (a: int[]) = printfn "%s" (a |> Array.map string |> String.concat " ")

let data = [| 4; 65; 2; -31; 0; 99; 2; 83 |]
show data
permutationSort data
show data
