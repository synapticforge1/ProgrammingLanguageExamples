# Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
# Transliterated from main_rs.rs (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let employees = [
    {name: "David", category: "Manager"} {name: "Alice", category: "Sales"} {name: "Joanna", category: "Director"}
    {name: "Henry", category: "Admin"} {name: "Tim", category: "Sales"} {name: "Juan", category: "Admin"}
]
for e in ($employees | sort-by name) {
    print $"($e.name | fill -a left -w 6) : ($e.category)"
}
