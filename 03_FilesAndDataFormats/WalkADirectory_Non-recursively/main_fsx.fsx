// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

Directory.GetFiles("rsc", "*.mp3")
|> Array.map Path.GetFileName
|> Array.sortWith (fun a b -> String.CompareOrdinal(a, b))
|> Array.iter (fun n -> printfn "%s" n)
