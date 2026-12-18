// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Park-Miller "minstd" generator, the same in every language: state starts at 1.
let mutable state = 1L

let randrange (n: int) : int =
    state <- state * 48271L % 2147483647L
    int (state % int64 n)

let oneOfN (n: int) : int =
    let mutable currentChoice = 1
    for i in 2 .. n do
        if randrange i = 0 then currentChoice <- i
    currentChoice

let results = Array.zeroCreate<int> 10
for _ in 1 .. 1000000 do
    let r = oneOfN 10
    results.[r - 1] <- results.[r - 1] + 1

printfn "[%s]" (results |> Array.map string |> String.concat ", ")
