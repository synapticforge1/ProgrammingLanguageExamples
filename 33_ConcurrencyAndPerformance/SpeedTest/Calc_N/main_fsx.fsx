// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_cs.cs.
open System
open System.Diagnostics
open System.Threading

let partial (n: int64) (a1: int64) : int64 =
    let mutable acc = 0L
    let r1 = n - a1
    let mutable a2 = a1
    while a2 <= r1 / 7L do
        let r2 = r1 - a2
        let x2 = a1 ^^^ a2
        let mutable a3 = a2
        while a3 <= r2 / 6L do
            let r3 = r2 - a3
            let x3 = x2 ^^^ a3
            let mutable a4 = a3
            while a4 <= r3 / 5L do
                let r4 = r3 - a4
                let x4 = x3 ^^^ a4
                let mutable a5 = a4
                while a5 <= r4 / 4L do
                    let r5 = r4 - a5
                    let x5 = x4 ^^^ a5
                    let mutable a6 = a5
                    while a6 <= r5 / 3L do
                        let r6 = r5 - a6
                        let x6 = x5 ^^^ a6
                        let mutable a7 = a6
                        while a7 <= r6 / 2L do
                            let a8 = r6 - a7
                            acc <- acc + (x6 ^^^ a7 ^^^ a8)
                            a7 <- a7 + 1L
                        a6 <- a6 + 1L
                    a5 <- a5 + 1L
                a4 <- a4 + 1L
            a3 <- a3 + 1L
        a2 <- a2 + 1L
    acc

let calcN (n: int64) =
    let sw = Stopwatch.StartNew()
    let maxA1 = n / 8L
    // shared.[0] is the next a1 to take, shared.[1] the running total
    let shared : int64[] = [| 0L; 0L |]
    let work () =
        let mutable sum = 0L
        let mutable go = true
        while go do
            let a1 = Interlocked.Increment(&shared.[0])
            if a1 > maxA1 then go <- false
            else sum <- sum + partial n a1
        Interlocked.Add(&shared.[1], sum) |> ignore
    let pool = Array.init Environment.ProcessorCount (fun _ -> Thread(work))
    for t in pool do t.Start()
    for t in pool do t.Join()
    printfn "n = %d, ans = %d" n shared.[1]
    eprintfn "n = %d, cost = %.6fs" n sw.Elapsed.TotalSeconds

for n in [ 100L; 160L; 300L; 400L; 500L; 600L ] do calcN n
