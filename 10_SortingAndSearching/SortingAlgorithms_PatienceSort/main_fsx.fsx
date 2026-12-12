// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Collections.Generic

let patienceSort (items: int[]) : int[] =
    // sort into piles: each card goes on the leftmost pile whose top is >= the card
    let piles = List<Stack<int>>()
    for x in items do
        let mutable lo = 0
        let mutable hi = piles.Count
        while lo < hi do
            let mid = (lo + hi) / 2
            if piles.[mid].Peek() < x then lo <- mid + 1 else hi <- mid
        if lo <> piles.Count then
            piles.[lo].Push x
        else
            let p = Stack<int>()
            p.Push x
            piles.Add p
    // merge the piles with a priority queue keyed on the top card
    let pq = PriorityQueue<Stack<int>, int>()
    for p in piles do pq.Enqueue(p, p.Peek())
    let result = Array.zeroCreate<int> items.Length
    for i in 0 .. items.Length - 1 do
        let p = pq.Dequeue()
        result.[i] <- p.Pop()
        if p.Count > 0 then pq.Enqueue(p, p.Peek())
    result

let a = [| 4; 65; 2; -31; 0; 99; 2; 83; 782; 1 |]
printfn "%s" (a |> Array.map string |> String.concat " ")
let sorted = patienceSort a
printfn "%s" (sorted |> Array.map string |> String.concat " ")
