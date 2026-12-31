// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func sumSq(s: [Int]) -> Int {
  return s.map{$0 * $0}.reduce(0, +)
}

var total = 0
for x in [1, 2, 3, 4, 5] { total += x * x }

print(sumSq(s: [1, 2, 3, 4, 5]))
print([1, 2, 3, 4, 5].reduce(0) { $0 + $1 * $1 })
print(total)
print(sumSq(s: []))
