// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Transliterated from main_ts.ts (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Each ranker returns (rank, (score, name)) pairs, best score first.
let scores : (int * string) list =
    [ (44, "Solomon"); (42, "Jason"); (42, "Errol")
      (41, "Garry"); (41, "Bernard"); (41, "Barry"); (39, "Stephen") ]

// Standard Competition Ranking (1224)
let scRank (items: (int * string)[]) (start: int) =
    let mutable lastScore = -1
    let mutable lastRank = start
    [| for i in 0 .. items.Length - 1 do
         if fst items.[i] <> lastScore then lastRank <- i + start
         lastScore <- fst items.[i]
         yield (float lastRank, items.[i]) |]

// Group boundaries: (first, last) index of each run of equal scores
let groups (items: (int * string)[]) =
    let res = ResizeArray<int * int>()
    let mutable n = 0
    while n < items.Length do
        let mutable e = n
        while e + 1 < items.Length && fst items.[e + 1] = fst items.[n] do e <- e + 1
        res.Add((n, e))
        n <- e + 1
    res

// Modified Competition Ranking (1334)
let mcRank (items: (int * string)[]) (start: int) =
    [| for (n, e) in groups items do
         for k in n .. e do yield (float (e + start), items.[k]) |]

// Dense Ranking (1223)
let dRank (items: (int * string)[]) (start: int) =
    [| let mutable rank = start - 1
       for (n, e) in groups items do
         rank <- rank + 1
         for k in n .. e do yield (float rank, items.[k]) |]

// Ordinal Ranking (1234)
let oRank (items: (int * string)[]) (start: int) =
    [| for i in 0 .. items.Length - 1 -> (float (i + start), items.[i]) |]

// Fractional Ranking (1, 2.5, 2.5, 5)
let fRank (items: (int * string)[]) (start: int) =
    [| for (n, e) in groups items do
         let mean = float (n + e) / 2.0 + float start
         for k in n .. e do yield (mean, items.[k]) |]

let items = List.toArray scores

printfn ""
printfn "Scores to be ranked (best first):"
for (s, name) in items do printfn "        %d %s" s name

let show (title: string) (ranks: (float * (int * string))[]) (frac: bool) =
    printfn ""
    printfn "%s:" title
    for (r, (s, name)) in ranks do
        let rs = if frac then r.ToString("F1") else (int r).ToString()
        printfn "  %3s, [%d, '%s']" rs s name

show "scRank" (scRank items 1) false
show "mcRank" (mcRank items 1) false
show "dRank" (dRank items 1) false
show "oRank" (oRank items 1) false
show "fRank" (fRank items 1) true
