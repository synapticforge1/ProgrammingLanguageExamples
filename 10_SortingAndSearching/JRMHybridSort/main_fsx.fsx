// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_cs.cs.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or Array.Sort(int[]) (introsort) otherwise.
open System
open System.Diagnostics

let builtinSort (a: int[]) = Array.Sort(a)

let radixSort (a: int[]) (mx: int) =
    let n = a.Length
    let mutable src = a
    let mutable dst = Array.zeroCreate<int> n
    let mutable shift = 0
    while shift < 32 && (mx >>> shift) > 0 do
        let cnt = Array.zeroCreate<int> 257
        for i in 0 .. n - 1 do
            let k = ((src.[i] >>> shift) &&& 255) + 1
            cnt.[k] <- cnt.[k] + 1
        for i in 0 .. 255 do
            cnt.[i + 1] <- cnt.[i + 1] + cnt.[i]
        for i in 0 .. n - 1 do
            let k = (src.[i] >>> shift) &&& 255
            dst.[cnt.[k]] <- src.[i]
            cnt.[k] <- cnt.[k] + 1
        let t = src
        src <- dst
        dst <- t
        shift <- shift + 8
    if not (Object.ReferenceEquals(src, a)) then Array.blit src 0 a 0 n

let engineSort (a: int[]) =
    let n = a.Length
    let mutable isSorted = true
    let mutable isRev = true
    let mutable mn = a.[0]
    let mutable mx = a.[0]
    for i in 1 .. n - 1 do
        if a.[i] < a.[i - 1] then isSorted <- false
        if a.[i] > a.[i - 1] then isRev <- false
        if a.[i] < mn then mn <- a.[i]
        if a.[i] > mx then mx <- a.[i]
    if isSorted then ()
    elif isRev then Array.Reverse(a)
    elif int64 mx - int64 mn < int64 n * 5L && mn >= 0 then radixSort a mx
    else builtinSort a

let hybridSort (a: int[]) =
    let n = a.Length
    if n < 10000 then builtinSort a
    else
        let f = a.[0]
        let m = a.[n / 2]
        let l = a.[n - 1]
        let structured = (f <= m && m <= l) || (f >= m && m >= l)
        if structured then builtinSort a else engineSort a

// Park-Miller "minstd": state starts at 1 for each size.
let makeData (scene: int) (size: int) =
    let d = Array.zeroCreate<int> size
    let mutable state = 1UL
    for i in 0 .. size - 1 do
        d.[i] <-
            match scene with
            | 0 -> 1
            | 1 -> i
            | 2 ->
                state <- state * 48271UL % 2147483647UL
                int (state % uint64 (size + 1))
            | _ -> size - i
    d

let sizes = [| 1000; 10000; 100000; 1000000 |]
let scenes = [| "ones"; "ascending"; "random"; "descending" |]
let names = [| "Array_Sort_builtin"; "RADIX_ENGINE"; "FS_HYBRID" |]
eprintf "%-20s" "Algorithm"
for s in sizes do eprintf " %-10d" s
eprintfn ""
for sc in 0 .. 3 do
    eprintfn "\n--- Data: %s ---" scenes.[sc]
    let first : int[][] = Array.zeroCreate 4   // the first algorithm's result for each size
    let agree = Array.create 4 true            // every result so far sorted and equal to the first
    for al in 0 .. 2 do
        eprintf "%-20s" names.[al]
        for si in 0 .. 3 do
            let n = sizes.[si]
            let d = makeData sc n
            let sum = d |> Array.sumBy int64
            let t0 = Stopwatch.GetTimestamp()
            if al = 0 then builtinSort d
            elif al = 1 then engineSort d
            else hybridSort d
            let t1 = Stopwatch.GetTimestamp()
            let sum2 = d |> Array.sumBy int64
            let mutable ordered = true
            for i in 1 .. n - 1 do
                if d.[i] < d.[i - 1] then ordered <- false
            if not ordered || sum <> sum2 then agree.[si] <- false
            if al = 0 then first.[si] <- d
            elif d <> first.[si] then agree.[si] <- false
            eprintf "%-11.4f" (float (t1 - t0) / float Stopwatch.Frequency)
        eprintfn ""
    for si in 0 .. 3 do
        let n = sizes.[si]
        if not agree.[si] then
            printfn "MISMATCH in %s %d" scenes.[sc] n
            exit 1
        let f = first.[si]
        printfn "%-10s %7d: sorted, sum %d, min %d, max %d" scenes.[sc] n (f |> Array.sumBy int64) f.[0] f.[n - 1]
printfn "All sorts agree."
