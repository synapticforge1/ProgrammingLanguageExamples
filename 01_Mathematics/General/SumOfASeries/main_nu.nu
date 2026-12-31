# Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
1..1000 | each { $in ** -2. } | math sum | into string --decimals 14 | print
