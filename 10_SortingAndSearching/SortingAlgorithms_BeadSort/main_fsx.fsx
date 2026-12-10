// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let beadSort (a: int[]) =
    let n = a.Length
    let mx = Array.max a
    let beads = Array2D.zeroCreate<byte> n mx
    for i in 0 .. n - 1 do
        for j in 0 .. a.[i] - 1 do
            beads.[i, j] <- 1uy
    for j in 0 .. mx - 1 do
        let mutable sum = 0
        for i in 0 .. n - 1 do
            sum <- sum + int beads.[i, j]
            beads.[i, j] <- 0uy
        for i in n - sum .. n - 1 do
            beads.[i, j] <- 1uy
    for i in 0 .. n - 1 do
        let mutable j = 0
        while j < mx && beads.[i, j] = 1uy do
            j <- j + 1
        a.[i] <- j

let show (a: int[]) = printfn "%s" (String.concat " " (Array.map string a))

let x = [| 5; 3; 1; 7; 4; 1; 1; 20 |]
show x
beadSort x
show x
