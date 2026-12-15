// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
open System

let now = DateTime.Now
eprintfn "%O" now
printfn "System time read: year >= 2025: %s" (if now.Year >= 2025 then "true" else "false")
