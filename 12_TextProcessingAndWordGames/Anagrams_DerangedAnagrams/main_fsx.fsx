// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Collections.Generic

let isDeranged (w1: string) (w2: string) =
    Seq.forall2 (fun a b -> a <> b) w1 w2

let words =
    File.ReadAllText("rsc/unixdict.txt").Split([| '\n'; '\r'; ' '; '\t' |], StringSplitOptions.RemoveEmptyEntries)

let anagrams = Dictionary<string, List<string>>()
for word in words do
    let key = String(Array.sort (word.ToCharArray()))
    match anagrams.TryGetValue key with
    | true, group -> group.Add word
    | _ -> anagrams.[key] <- List<string>([ word ])

let longest =
    anagrams.Values
    |> Seq.collect (fun group ->
        seq {
            for a in 0 .. group.Count - 1 do
                for b in a + 1 .. group.Count - 1 do
                    if isDeranged group.[a] group.[b] then yield (group.[a], group.[b])
        })
    |> Seq.fold (fun best (w1, w2) ->
        match best with
        | Some (b1: string, _) when b1.Length >= w1.Length -> best
        | _ -> Some (w1, w2)) None

match longest with
| Some (w1, w2) -> printfn "%s %s" w1 w2
| None -> ()
