# Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let nums = [2 4 3 1 2]
print ($nums | str join " ")
print ($nums | sort | str join " ")
