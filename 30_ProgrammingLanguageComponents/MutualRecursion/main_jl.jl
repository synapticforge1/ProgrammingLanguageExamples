# Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
F(n) = n < 1 ? one(n) : n - M(F(n - 1))
M(n) = n < 1 ? zero(n) : n - F(M(n - 1))

println("[", join([F(i) for i = 0:19], ", "), "]")
println("[", join([M(i) for i = 0:19], ", "), "]")
