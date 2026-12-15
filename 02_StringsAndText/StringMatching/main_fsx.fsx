// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let tf (b: bool) = if b then "True" else "False"

let s1 = "abracadabra"
let s2 = "abra"
printfn "%s begins with %s: %s" s1 s2 (tf (s1.StartsWith(s2)))
printfn "%s ends with %s: %s" s1 s2 (tf (s1.EndsWith(s2)))
if s1.Contains(s2) then
    let rec find (from: int) =
        match s1.IndexOf(s2, from) with
        | -1 -> []
        | loc -> loc :: find (loc + 1)
    let indices = find 0 |> List.map string |> String.concat ", "
    printfn "%s contains %s at these indices: %s" s1 s2 indices
else
    printfn "%s does not contain %s." s1 s2
