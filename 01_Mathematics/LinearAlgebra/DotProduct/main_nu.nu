# Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def 'math dot' [v] {
  zip $v | each { math product } | math sum
}

print ([1 3 -5] | math dot [4 -2 -1])
