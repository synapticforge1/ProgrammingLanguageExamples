// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Threading

// One thread per value: sleep value*50 ms, then append the value to the result.
let sleepSort (a: int[]) =
    let result = System.Collections.Generic.List<int>()
    let threads =
        a |> Array.map (fun v ->
            Thread(fun () ->
                Thread.Sleep(v * 50)
                lock result (fun () -> result.Add v)))
    for t in threads do t.Start()
    for t in threads do t.Join()
    result.CopyTo(a)

let a = [| 3; 1; 4; 1; 5; 9; 2; 6 |]
printfn "%s" (System.String.Join(" ", a))
sleepSort a
printfn "%s" (System.String.Join(" ", a))
