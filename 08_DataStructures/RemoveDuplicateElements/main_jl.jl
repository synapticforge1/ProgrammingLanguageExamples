# Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
a = Any[1, 2, 3, "a", "b", "c", 2, 3, 4, "b", "c", "d"]
show_item(x) = x isa AbstractString ? "'$x'" : string(x)
println("[", join(map(show_item, unique(a)), ", "), "]")
