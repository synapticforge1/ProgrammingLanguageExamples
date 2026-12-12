// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data (the functions of main_py.py; times go to stderr). See ATTRIBUTION.md.
open System
open System.Diagnostics

let reps = 10000
let mutable sink = 0L

let nothing () = ()

let identity (x: int) = x

let rec qsort (l: int list) : int list =
    match l with
    | [] | [ _ ] -> l
    | p :: rest ->
        let lt = rest |> List.filter (fun y -> y < p)
        let ge = rest |> List.filter (fun y -> y >= p)
        qsort lt @ [ p ] @ qsort ge

let show (v: int list) = "[" + String.Join(", ", v) + "]"

// microseconds per call of f, measured with a Stopwatch as in the Rosetta Code solution
let usec (f: unit -> unit) =
    let timer = Stopwatch()
    timer.Start()
    for _ in 1 .. reps do
        f ()
    timer.Stop()
    timer.Elapsed.TotalMilliseconds * 1000.0 / float reps

let report (label: string) (f: unit -> unit) =
    eprintfn "%s takes %.4f microseconds per call" label (usec f)

printfn "nothing() -> none"
report "nothing()" (fun () -> nothing ())
printfn "identity(1) -> %d" (identity 1)
report "identity(1)" (fun () -> sink <- sink + int64 (identity 1))
printfn "pow(2, 30) -> %d" (int64 (Math.Pow(2.0, 30.0)))
report "pow(2, 30)" (fun () -> sink <- sink + int64 (Math.Pow(2.0, 30.0)))
for n in 0 .. 9 do
    printfn "qsort(range(%d)) -> %s" n (show (qsort [ 0 .. n - 1 ]))
    report (sprintf "qsort(range(%d))" n) (fun () -> sink <- sink + int64 (List.length (qsort [ 0 .. n - 1 ])))
