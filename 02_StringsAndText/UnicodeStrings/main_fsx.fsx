// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let u = "abcdé"
// EnumerateRunes yields code points (u.[u.Length - 1] would give a UTF-16 unit)
printfn "%d" (u.EnumerateRunes() |> Seq.last).Value
