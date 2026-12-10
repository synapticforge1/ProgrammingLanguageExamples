// Rosetta Code: Sort a list of object identifiers - https://rosettacode.org/wiki/Sort_a_list_of_object_identifiers
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let testCases =
    [ "1.3.6.1.4.1.11.2.17.19.3.4.0.10"
      "1.3.6.1.4.1.11.2.17.5.2.0.79"
      "1.3.6.1.4.1.11.2.17.19.3.4.0.4"
      "1.3.6.1.4.1.11150.3.4.0.1"
      "1.3.6.1.4.1.11.2.17.19.3.4.0.1"
      "1.3.6.1.4.1.11150.3.4.0" ]

// "constructor" parses string representation
let parseOid (s: string) : bigint[] =
    s.Split('.') |> Array.map bigint.Parse

// lexicographic definition: less if prefix or if element is <
let compareOid (a: bigint[]) (b: bigint[]) : int =
    let n = min a.Length b.Length
    let rec go i =
        if i = n then compare a.Length b.Length
        else
            let c = compare a.[i] b.[i]
            if c <> 0 then c else go (i + 1)
    go 0

testCases
|> List.map (fun s -> s, parseOid s)
|> List.sortWith (fun (_, a) (_, b) -> compareOid a b)
|> List.iter (fun (s, _) -> printfn "%s" s)
