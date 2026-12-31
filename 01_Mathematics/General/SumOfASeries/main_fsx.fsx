// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let invsqr (n: float) = 1.0 / (n * n)

let mutable sum = 0.0
for i in 1 .. 1000 do
    sum <- sum + invsqr (float i)
printfn "%.14f" sum
