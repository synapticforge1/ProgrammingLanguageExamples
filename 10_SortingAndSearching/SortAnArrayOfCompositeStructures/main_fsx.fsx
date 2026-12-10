// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Employee = { Name: string; Category: string }

let employees =
    [ { Name = "David"; Category = "Manager" }; { Name = "Alice"; Category = "Sales" }
      { Name = "Joanna"; Category = "Director" }; { Name = "Henry"; Category = "Admin" }
      { Name = "Tim"; Category = "Sales" }; { Name = "Juan"; Category = "Admin" } ]

for e in List.sortWith (fun a b -> System.String.CompareOrdinal(a.Name, b.Name)) employees do
    printfn "%-6s : %s" e.Name e.Category
