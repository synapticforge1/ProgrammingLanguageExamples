// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The ^ operator is overloaded for Matrix: m ^ n is the matrix m multiplied n times.
struct Matrix {
  var data: [[Int]]

  static func identity(_ size: Int) -> Matrix {
    return Matrix(data: (0..<size).map { i in (0..<size).map { j in i == j ? 1 : 0 } })
  }

  static func * (lhs: Matrix, rhs: Matrix) -> Matrix {
    return Matrix(data: lhs.data.map { row in
      (0..<rhs.data[0].count).map { c in
        (0..<row.count).reduce(0) { sum, k in sum + row[k] * rhs.data[k][c] }
      }
    })
  }

  static func ^ (lhs: Matrix, pow: Int) -> Matrix {
    precondition(pow >= 0, "Only non-negative, integer powers allowed")
    var accumulator = Matrix.identity(lhs.data.count)
    for _ in 0..<pow {
      accumulator = accumulator * lhs
    }
    return accumulator
  }

  func printTable() {
    for row in data {
      print(row.map { cell in
        let s = String(cell)
        return String(repeating: " ", count: max(0, 5 - s.count)) + s
      }.joined(separator: " "))
    }
  }
}

let m = Matrix(data: [[3, 2], [2, 1]])
for i in 0..<11 {
  print("\n\(i):")
  (m ^ i).printTable()
}
