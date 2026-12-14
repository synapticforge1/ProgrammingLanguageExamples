# Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
mut a = [1]
$a = $a | append 3
$a = $a | update 0 2
print $a.0
