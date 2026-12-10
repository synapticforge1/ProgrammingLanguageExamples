// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let countryCity = [ ("UK", "London"); ("US", "New York"); ("US", "Birmingham"); ("UK", "Birmingham") ]

// List.sortBy is a stable sort: equal keys keep their original order.
let citySorted = countryCity |> List.sortBy (fun (_, city) -> city)
let countrySorted = countryCity |> List.sortBy (fun (country, _) -> country)

let show items =
    for (country, city) in items do
        printfn "%s %s" country city

printfn "Original:"
show countryCity
printfn "\nWhen sorted by city:"
show citySorted
printfn "\nWhen sorted by country:"
show countrySorted
