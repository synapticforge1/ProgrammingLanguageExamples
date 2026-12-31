// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Transliterated from main_cs.cs (Rosetta Code's F# section has no matching solution here). Task text: GFDL 1.3. See ATTRIBUTION.md.
let rec ackermann (m: int64) (n: int64) : int64 =
    if m = 0L then n + 1L
    elif n = 0L then ackermann (m - 1L) 1L
    else ackermann (m - 1L) (ackermann m (n - 1L))

for m in 0L .. 4L do
    for n in 0L .. 4L - m do
        printfn "A(%d, %d) = %d" m n (ackermann m n)
