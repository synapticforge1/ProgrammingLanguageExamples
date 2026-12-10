// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Deterministic LCG shared by every language version of this example.
let mutable state = 12345u

let rnd () : uint32 =
    state <- state * 1664525u + 1013904223u
    state >>> 16

let isSorted (a: int[]) =
    let mutable ok = true
    for i in 1 .. a.Length - 1 do
        if a.[i] < a.[i - 1] then ok <- false
    ok

let shuffle (a: int[]) =
    for i in a.Length - 1 .. -1 .. 1 do
        let j = int (rnd () % uint32 (i + 1))
        let t = a.[i]
        a.[i] <- a.[j]
        a.[j] <- t

let bogosort (a: int[]) =
    while not (isSorted a) do
        shuffle a

let show (a: int[]) =
    printfn "%s" (a |> Array.map string |> String.concat " ")

let numbers = [| 4; 2; 5; 1; 3; 2 |]
show numbers
bogosort numbers
show numbers
