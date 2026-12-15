// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let multisplit (text: string) (sep: string list) : string =
    let matches = System.Collections.Generic.List<string>()
    let mutable lastmatch = 0
    let mutable i = 0
    while i < text.Length do
        let j = sep |> List.tryFindIndex (fun s -> System.String.CompareOrdinal(text, i, s, 0, s.Length) = 0 && i + s.Length <= text.Length)
        match j with
        | Some j ->
            if i > lastmatch then matches.Add("'" + text.Substring(lastmatch, i - lastmatch) + "'")
            matches.Add(sprintf "(%d, %d)" j i)
            i <- i + sep.[j].Length
            lastmatch <- i
        | None -> i <- i + 1
    if i > lastmatch then matches.Add("'" + text.Substring(lastmatch, i - lastmatch) + "'")
    "[" + String.concat ", " matches + "]"

printfn "%s" (multisplit "a!===b=!=c" [ "=="; "!="; "=" ])
printfn "%s" (multisplit "a!===b=!=c" [ "!="; "=="; "=" ])
