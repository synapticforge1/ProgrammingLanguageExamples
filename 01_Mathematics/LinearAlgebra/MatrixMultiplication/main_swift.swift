// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and output format (the matrices and the "[%8.2f, ...]" rows of main_py.py; fmt8 pads by hand so no Foundation is needed). See ATTRIBUTION.md.
@inlinable
public func matrixMult<T: Numeric>(_ m1: [[T]], _ m2: [[T]]) -> [[T]] {
  let n = m1[0].count
  let m = m1.count
  let p = m2[0].count

  guard m != 0 else {
    return []
  }

  precondition(n == m2.count)

  var ret = Array(repeating: Array(repeating: T.zero, count: p), count: m)

  for i in 0..<m {
    for j in 0..<p {
      for k in 0..<n {
        ret[i][j] += m1[i][k] * m2[k][j]
      }
    }
  }

  return ret
}

// "%8.2f" of a whole number
func fmt8(_ x: Double) -> String {
  let s = String(Int(x)) + ".00"
  return String(repeating: " ", count: max(0, 8 - s.count)) + s
}

public func printMatrix(_ matrix: [[Double]]) {
  for row in matrix {
    print("[" + row.map(fmt8).joined(separator: ", ") + "]")
  }
}

let m1: [[Double]] = [
  [-1, 1, 4],
  [6, -4, 2],
  [-3, 5, 0],
  [3, 7, -2]
]

let m2: [[Double]] = [
  [-1, 1, 4, 8],
  [6, 9, 10, 2],
  [11, -4, 5, -3]
]

let m3 = matrixMult(m1, m2)

printMatrix(m3)
