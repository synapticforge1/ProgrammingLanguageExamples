// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.IO

let grid = "NDE OKG ELW"

let counts (s: string) = s |> Seq.countBy id |> Map.ofSeq

// Keeps the words (3 to 9 letters) that contain the middle letter and can be made from the grid.
let solve (grid: string) (dictionary: seq<string>) =
    let chars = grid.ToLower().Replace(" ", "")
    let gridCount = counts chars
    let mid = chars.[4]
    dictionary
    |> Seq.filter (fun word ->
        word.Contains mid
        && counts word
           |> Map.forall (fun c n -> (Map.tryFind c gridCount |> Option.defaultValue 0) >= n))

let words =
    File.ReadAllText("rsc/unixdict.txt").ToLower().Split([| ' '; '\t'; '\r'; '\n' |], System.StringSplitOptions.RemoveEmptyEntries)
    |> Seq.filter (fun w -> w.Length > 2 && w.Length < 10)

let found = solve grid words |> Seq.toList
printfn "Found %d words:" found.Length
found |> List.iter (printfn "%s")
