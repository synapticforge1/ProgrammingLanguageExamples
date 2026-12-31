# Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
println(sum([1,2,3,4,5].^2))
println(sum([x^2 for x in [1,2,3,4,5]]))
println(mapreduce(x->x^2, +, collect(1:5)))
println(sum([x^2 for x in []], init=0))
