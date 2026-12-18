// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated so n = 0 and n = 5 work (stride by n.signum() traps for n = 0). See ATTRIBUTION.md.
func lex(n: Int) -> [Int] {
  return stride(from: 1, through: n, by: n < 1 ? -1 : 1).map({ String($0) }).sorted { Array($0.utf8).lexicographicallyPrecedes(Array($1.utf8)) }.compactMap(Int.init)
}

print("In lexicographical order:\n")
for n in [0, 5, 13, 21, -22] {
  let s = String(n)
  print("\(String(repeating: " ", count: 3 - s.count))\(s): [\(lex(n: n).map { String($0) }.joined(separator: ", "))]")
}
