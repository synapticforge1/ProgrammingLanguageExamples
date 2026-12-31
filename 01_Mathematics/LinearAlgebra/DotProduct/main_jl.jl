# Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. All three forms of the RC code are kept; the result is printed once.
using LinearAlgebra

x = [1, 3, -5]
y = [4, -2, -1]
z = dot(x, y)
z = x'*y
z = x ⋅ y
println(z)
