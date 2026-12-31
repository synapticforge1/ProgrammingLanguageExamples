// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func identityMatrix(size: Int) -> [[Int]] {
  return (0..<size).map({i in
    return (0..<size).map({ $0 == i ? 1 : 0})
  })
}

print("\nIdentity_Matrix_n5: \n")
for row in identityMatrix(size: 5) {
  print("[" + row.map { String($0) }.joined(separator: ", ") + "]")
}
