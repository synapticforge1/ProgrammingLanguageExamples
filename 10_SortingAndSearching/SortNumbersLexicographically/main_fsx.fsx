// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let lexOrder (n: int) : string[] =
    let first, last = if n < 1 then n, 1 else 1, n
    [| for i in first .. last -> string i |]
    |> Array.sortWith (fun a b -> System.String.CompareOrdinal(a, b))

printfn "In lexicographical order:\n"
for n in [ 0; 5; 13; 21; -22 ] do
    printfn "%3d: [%s]" n (String.concat ", " (lexOrder n))
