// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data (the 3x3 matrix and the output format of main_py.py). See ATTRIBUTION.md.
@inlinable
public func matrixTranspose<T>(_ matrix: [[T]]) -> [[T]] {
  guard !matrix.isEmpty else {
    return []
  }
  var ret = Array(repeating: [T](), count: matrix[0].count)
  for row in matrix {
    for j in 0..<row.count {
      ret[j].append(row[j])
    }
  }
  return ret
}

@inlinable
public func printMatrix<T>(_ label: String, _ matrix: [[T]]) {
  print("\(label):")
  for row in matrix {
    print("  \(row)")
  }
  print()
}

let m1 = [
  [1, 2, 3],
  [4, 5, 6],
  [7, 8, 9]
]
printMatrix("Original", m1)
let m2 = matrixTranspose(m1)
printMatrix("Transposed", m2)
