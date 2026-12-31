# Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def identity-matrix [n: int] {
  ..<$n | each {|i| ..<$n | each { $in == $i | into int } }
}

print "\nIdentity_Matrix_n5: \n"
identity-matrix 5 | each {|row| $"[($row | str join ', ')]" } | str join "\n" | print
