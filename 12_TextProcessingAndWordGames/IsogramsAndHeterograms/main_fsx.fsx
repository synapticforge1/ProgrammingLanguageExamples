// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

// Returns n when every character of the word is used exactly n times, else 0
let isogramLevel (word: string) : int =
    let counts = word.ToLowerInvariant() |> Seq.countBy id |> Seq.map snd |> Seq.toList
    match counts with
    | [] -> 0
    | n :: rest -> if List.forall (fun c -> c = n) rest then n else 0

let pyList (v: string list) =
    "[" + String.Join(", ", v |> List.map (fun w -> "'" + w + "'")) + "]"

let path = Path.Combine("rsc", "unixdict.txt")
if not (File.Exists path) then
    printfn "Error: Could not find the file at rsc/unixdict.txt"
else
    let leveled =
        File.ReadAllLines path
        |> Array.map (fun line -> line.Trim())
        |> Array.map (fun w -> (isogramLevel w, w))
        |> Array.filter (fun (n, _) -> n > 0)

    // Longest first, then alphabetical
    let sortWords (ws: string list) =
        ws |> List.sortWith (fun a b ->
            if a.Length <> b.Length then compare b.Length a.Length
            else String.CompareOrdinal(a, b))

    let wordsOf n =
        leveled |> Array.filter (fun (k, _) -> k = n) |> Array.map snd |> Array.toList |> sortWords

    let levels = leveled |> Array.map fst |> Array.distinct |> Array.sortDescending
    for k in levels do
        if k > 1 then
            let ws = wordsOf k
            printfn "(%d) %d-isograms: %s" ws.Length k (pyList ws)

    let minChars = 10
    let large = wordsOf 1 |> List.filter (fun w -> w.Length > minChars)
    printfn "\n(%d) heterograms with more than %d chars:" large.Length minChars
    printfn "%s" (pyList large)
