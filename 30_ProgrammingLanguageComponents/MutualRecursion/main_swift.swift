// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift syntax (labels, ranges, print). See ATTRIBUTION.md.
func F(_ n: Int) -> Int {
  return n == 0 ? 1 : n - M(F(n-1))
}

func M(_ n: Int) -> Int {
  return n == 0 ? 0 : n - F(M(n-1))
}

print("[" + (0..<20).map { String(F($0)) }.joined(separator: ", ") + "]")
print("[" + (0..<20).map { String(M($0)) }.joined(separator: ", ") + "]")
