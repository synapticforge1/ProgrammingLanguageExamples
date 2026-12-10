// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let strings = [ "Here"; "are"; "some"; "sample"; "strings"; "to"; "be"; "sorted" ]

// descending length, then ascending case-insensitive order
let sorted =
    strings
    |> List.sortWith (fun l r ->
        if l.Length <> r.Length then compare r.Length l.Length
        else System.String.Compare(l, r, System.StringComparison.OrdinalIgnoreCase))

printfn "%s" (String.concat " " sorted)
