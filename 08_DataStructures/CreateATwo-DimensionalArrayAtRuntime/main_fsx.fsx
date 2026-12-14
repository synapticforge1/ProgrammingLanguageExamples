// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let width = 4   // rows (read with Console.ReadLine on the RC page)
let height = 5  // columns
let arr = Array2D.create width height 0
for i in 0 .. width - 1 do
    for j in 0 .. height - 1 do
        arr.[i, j] <- 1 + i + j

for i in 0 .. width - 1 do
    let parts = [ for j in 0 .. height - 1 -> string arr.[i, j] ]
    printfn "[ %s ]" (String.concat ", " parts)
