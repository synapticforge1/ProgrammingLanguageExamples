// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

let words =
    File.ReadAllLines "rsc/unixdict.txt"
    |> Array.map (fun l -> l.Trim().ToLowerInvariant())
    |> Array.filter (fun l -> l.Length > 0)

// Returns true if strings s1 and s2 (same length) differ by exactly one character.
let oneAway (s1: string) (s2: string) =
    let mutable diff = 0
    for i in 0 .. s1.Length - 1 do
        if s1.[i] <> s2.[i] then diff <- diff + 1
    diff = 1

// Breadth-first search over the words of the same length, neighbours in word-list order.
let wordLadder (from: string) (target: string) =
    let s = Array.IndexOf(words, from)
    let t = Array.IndexOf(words, target)
    if s < 0 then printfn "Word '%s' not in dictionary." from
    elif t < 0 then printfn "Word '%s' not in dictionary." target
    else
        let len = from.Length
        let parent = Array.create words.Length -2
        let queue = Array.zeroCreate<int> words.Length
        let mutable head = 0
        let mutable tail = 0
        let mutable found = false
        parent.[s] <- -1
        queue.[tail] <- s
        tail <- tail + 1
        while not found && head < tail do
            let cur = queue.[head]
            head <- head + 1
            let mutable i = 0
            while not found && i < words.Length do
                if parent.[i] = -2 && words.[i].Length = len && oneAway words.[i] words.[cur] then
                    parent.[i] <- cur
                    if i = t then
                        found <- true
                        let path = ResizeArray<int>()
                        let mutable k = i
                        while k <> -1 do
                            path.Add k
                            k <- parent.[k]
                        path.Reverse()
                        printfn "%s" (System.String.Join(" -> ", path |> Seq.map (fun j -> words.[j])))
                    else
                        queue.[tail] <- i
                        tail <- tail + 1
                i <- i + 1
        if not found then printfn "%s can not be turned into %s" from target

wordLadder "boy" "man"
wordLadder "girl" "lady"
wordLadder "john" "jane"
wordLadder "alien" "drool"
wordLadder "child" "adult"
