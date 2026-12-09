# Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
a = [2, 4, 3, 1, 2]
println(join(a, " "))
sort!(a) # in-place/mutating sort
println(join(a, " "))
