// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Transliterated from main_ts.ts (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let stripChars (s: string) (r: string) : string =
    s |> Seq.filter (fun c -> not (r.Contains c)) |> Seq.toArray |> System.String

printfn "%s" (stripChars "She was a soul stripper. She took my heart!" "aei")
