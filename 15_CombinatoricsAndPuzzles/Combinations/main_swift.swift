// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func addCombo(prevCombo: [Int], pivotList: [Int]) -> [([Int], [Int])] {
  var pivotList = pivotList
  return (0..<pivotList.count)
    .map {
      _ -> ([Int], [Int]) in
      (prevCombo + [pivotList.remove(at: 0)], pivotList)
    }
}
func combosOfLength(n: Int, m: Int) -> [[Int]] {

  return [Int](1...m)
    .reduce([([Int](), [Int](0..<n))]) {
      (accum, _) in
      accum.flatMap { addCombo(prevCombo: $0.0, pivotList: $0.1) }
    }.map {
      $0.0
    }
}

for c in combosOfLength(n: 5, m: 3) {
  print(c.map { String($0) }.joined(separator: " "))
}
