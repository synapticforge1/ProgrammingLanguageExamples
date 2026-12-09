# Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
lst = Pair[Pair("David", "Manager"),
           Pair("Alice", "Sales"),
           Pair("Joanna", "Director"),
           Pair("Henry", "Admin"),
           Pair("Tim", "Sales"),
           Pair("Juan", "Admin")]

sort!(lst; by=first)
for p in lst
    println(rpad(first(p), 6), " : ", last(p))
end
