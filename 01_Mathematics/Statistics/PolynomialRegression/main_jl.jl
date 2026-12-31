# Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using Printf

polyfit(x::Vector, y::Vector, deg::Int) = collect(v ^ p for v in x, p in 0:deg) \ y

x = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
y = [1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321]
coeffs = [@sprintf("%.1f", c) for c in reverse(polyfit(x, y, 2))]
println("Coefficients (High to Low): [", join(coeffs, ", "), "]")
println("Equation: ", coeffs[1], "x^2 + ", coeffs[2], "x + ", coeffs[3])
