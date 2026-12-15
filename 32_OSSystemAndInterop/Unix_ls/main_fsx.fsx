// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

Directory.GetFileSystemEntries(".")
|> Array.map Path.GetFileName
|> Array.sortWith (fun a b -> String.CompareOrdinal(a, b))
|> Array.iter (fun n -> printfn "%s" n)
