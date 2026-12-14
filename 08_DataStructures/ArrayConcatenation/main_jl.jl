# Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
a = [1, 2, 3, 4, 5]
b = fill(6, 5)
ab = [a; b]
# the above bracket notation simply generates a call to vcat
@assert ab == vcat(a, b)
println(a, " ~ ", b, " => ", ab)
