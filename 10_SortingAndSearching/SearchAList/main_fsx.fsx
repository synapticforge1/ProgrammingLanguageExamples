// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
let haystack = [| "Zig"; "Zag"; "Wally"; "Ronald"; "Bush"; "Krusty"; "Charlie"; "Bush"; "Bozo" |]
for needle in [ "Washington"; "Bush" ] do
    let idx = Array.IndexOf(haystack, needle)
    if idx < 0 then printfn "%s is not in haystack" needle
    else printfn "%d %s" idx needle
