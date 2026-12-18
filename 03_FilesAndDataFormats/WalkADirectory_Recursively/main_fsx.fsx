// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

let root = Path.GetFullPath "rsc/music"

Directory.GetFiles(root, "*.mp3", SearchOption.AllDirectories)
|> Array.map (fun f -> Path.GetRelativePath(root, f).Replace('\\', '/'))
|> Array.sortWith (fun a b -> String.CompareOrdinal(a, b))
|> Array.iter (fun n -> printfn "%s" n)
