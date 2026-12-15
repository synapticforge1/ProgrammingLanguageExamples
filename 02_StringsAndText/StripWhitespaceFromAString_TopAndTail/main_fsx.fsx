// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

let show (s: string) =
    printfn "'%s'" (s.Replace("\t", "\\t").Replace("\r", "\\r").Replace("\n", "\\n"))

let s = " \t \r \n String with spaces  \t  \r  \n  "
show s
show (s.TrimStart())
show (s.TrimEnd())
show (s.Trim())
