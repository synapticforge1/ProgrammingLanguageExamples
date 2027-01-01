// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
open System
open System.Collections.Generic
open System.Diagnostics

let maxN = 7

let contains (sp: string) (p: string) = sp.Contains(p, StringComparison.Ordinal)

/// All arrangements of the first k characters of s by position, in lexicographic index order (like itertools.permutations).
let permutations (s: string) (k: int) : string list =
    let rec go (used: Set<int>) (cur: char list) : string list =
        if cur.Length = k then [ String(List.rev cur |> List.toArray) ]
        else
            [ for i in 0 .. k - 1 do
                if not (used.Contains i) then
                    yield! go (used.Add i) (s.[i] :: cur) ]
    go Set.empty []

let allPerms (n: int) : string[] =
    permutations ("ABCDEFGHIJKLMNOPQRSTUVWXYZ".Substring(0, n)) n |> List.toArray

let check (sp: string) (perms: string[]) =
    for p in perms do
        if not (contains sp p) then failwith "Not every permutation is in the superpermutation"

/// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
let sPerm0 (n: int) : string =
    let perms = allPerms n
    let toFind = HashSet<string>(perms |> Array.skip 1)
    let mutable sp = perms.[0]
    while toFind.Count > 0 do
        let mutable skip = 1
        let mutable found = false
        while not found && skip < n do
            let trials = permutations (sp.Substring(sp.Length - n)) skip
            let tail = sp.Substring(sp.Length - (n - skip))
            let hit = trials |> List.tryFind (fun t -> toFind.Contains(tail + t))
            match hit with
            | Some t ->
                sp <- sp + t
                toFind.Remove(tail + t) |> ignore
                found <- true
            | None -> skip <- skip + 1
    check sp perms
    sp

/// Concatenate all perms, last to first, if not already part of the concatenation.
let sPerm1 (n: int) : string =
    let perms = allPerms n
    let mutable sp = ""
    for i in perms.Length - 1 .. -1 .. 0 do
        if not (contains sp perms.[i]) then sp <- sp + perms.[i]
    check sp perms
    sp

/// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
let sPerm2 (n: int) : string =
    let perms = allPerms n
    let mutable sp = ""
    let mutable lo = 0
    let mutable hi = perms.Length - 1
    while lo <= hi do
        let nxt = perms.[lo]
        lo <- lo + 1
        if not (contains sp nxt) then sp <- sp + nxt
        if lo <= hi then
            let nxt2 = perms.[hi]
            hi <- hi - 1
            if not (contains sp nxt2) then sp <- sp + nxt2
    check sp perms
    sp

/// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
let sPerm3 (sign: int) (n: int) : string =
    let perms = allPerms n
    let taken = Array.zeroCreate<bool> perms.Length
    let mutable sp = ""
    for _ in 1 .. perms.Length do
        let lastN = if sp.Length < n then sp else sp.Substring(sp.Length - n)
        let m = min n lastN.Length
        let mutable best = -1
        let mutable bestVal = -1000000
        for i in 0 .. perms.Length - 1 do
            if not taken.[i] then
                let mutable score = 0
                for j in 0 .. m - 1 do
                    if perms.[i].[j] = lastN.[j] then score <- score + 1
                if sign * score > bestVal then
                    bestVal <- sign * score
                    best <- i
        taken.[best] <- true
        if not (contains sp perms.[best]) then sp <- sp + perms.[best]
    check sp perms
    sp

let algos : (string * string * (int -> string)) list =
    [ "s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", sPerm0
      "s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", sPerm1
      "s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", sPerm2
      "s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", sPerm3 1
      "s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", sPerm3 -1 ]

let longest = Array.init (maxN + 1) (fun n -> (Seq.fold (*) 1L (seq { 1L .. int64 n })) * int64 n)

printfn "Generate a short Superpermutation of n characters A... as a string using various algorithms."
// (name, weight, run time in seconds) of each algorithm
let results =
    [ for (name, doc, func) in algos do
        printf "\n###\n### %s\n###\n" name
        printf "\n%s\n\n" doc
        let mutable w = 1.0
        let watch = Stopwatch()
        for n in 1 .. maxN do
            watch.Start()
            let len = int64 (func n).Length
            watch.Stop()
            let r = float len / float longest.[n]
            let wt = r * r
            printfn "  For N=%d: SP length %5d Max: %5d Weight: %5.2f" n len longest.[n] wt
            w <- w * wt
        let w = 1.0 / Math.Pow(w, 1.0 / float maxN)
        printfn "%29s Overall Weight: %5.2f" "" w
        let seconds = watch.Elapsed.TotalSeconds
        eprintfn "  %s: %.1f seconds" name seconds
        yield name, w, seconds ]

printfn "\n###\n### Algorithms ordered by shortest superpermutations first\n###"
for (name, w, _) in List.sortBy (fun (_, w, _) -> -w) results do
    printfn "%12s (%.3f)" name w

eprintfn "\n###\n### Algorithms ordered by shortest runtime first\n###"
for (name, _, t) in List.sortBy (fun (_, _, t) -> t) results do
    eprintfn "%12s (%.3f)" name t
