// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
let mutable state = 1L

let nextNumber () =
    state <- state * 48271L % 2147483647L
    float state / 2147483647.0

let sd1 (numbers: float[]) =
    if numbers.Length > 0 then
        let mean = Array.sum numbers / float numbers.Length
        let sd = sqrt ((numbers |> Array.sumBy (fun n -> (n - mean) * (n - mean))) / float numbers.Length)
        sd, mean
    else
        0.0, 0.0

let sd2 (numbers: float[]) =
    if numbers.Length > 0 then
        let mutable sx = 0.0
        let mutable sxx = 0.0
        let mutable n = 0.0
        for x in numbers do
            sx <- sx + x
            sxx <- sxx + x * x
            n <- n + 1.0
        sqrt (n * sxx - sx * sx) / n, sx / n
    else
        0.0, 0.0

let histogram (numbers: float[]) =
    let h = Array.zeroCreate<int> 10
    let maxwidth = 50 // characters
    for n in numbers do
        let bin = int (n * 10.0)
        h.[bin] <- h.[bin] + 1
    let mx = Array.max h
    printfn ""
    h |> Array.iteri (fun n i -> printfn "%3.1f: %s" (float n / 10.0) (String.replicate (i * maxwidth / mx) "+"))
    printfn ""

for i in 1 .. 5 do
    let size = pown 10 i
    let n = Array.init size (fun _ -> nextNumber ())
    printfn "\n##\n## %i numbers\n##" size
    sd1 n ||> printfn "  Naive  method: sd: %8.6f, mean: %8.6f"
    sd2 n ||> printfn "  Second method: sd: %8.6f, mean: %8.6f"
    histogram n
