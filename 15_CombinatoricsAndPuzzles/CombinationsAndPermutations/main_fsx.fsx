// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let permutation (n: int) (k: int) : bigint =
    let mutable result = 1I
    for i in n .. -1 .. n - k + 1 do
        result <- result * bigint i
    result

let combination (n: int) (k: int) : bigint =
    // combination(n, k) = combination(n, n-k): use the smaller k
    let k = if n - k < k then n - k else k
    let mutable result = permutation n k
    for d in k .. -1 .. 1 do
        result <- result / bigint d
    result

for j in 1 .. 11 do
    printfn "P(12.0,%d.0) = %O" j (permutation 12 j)
for k in 10 .. 10 .. 50 do
    printfn "C(60.0,%d.0) = %O" k (combination 60 k)
