# Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using Printf

s = sum(k -> 1/k^2, 1:1000)
@printf("%.14f\n", s)
