// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and the output format of main_py.py. See ATTRIBUTION.md.
import Foundation

func cholesky(matrix: [Double], n: Int) -> [Double] {
  var res = [Double](repeating: 0, count: matrix.count)

  for i in 0..<n {
    for j in 0..<i+1 {
      var s = 0.0

      for k in 0..<j {
        s += res[i * n + k] * res[j * n + k]
      }

      if i == j {
        res[i * n + j] = (matrix[i * n + i] - s).squareRoot()
      } else {
        res[i * n + j] = (1.0 / res[j * n + j] * (matrix[i * n + j] - s))
      }
    }
  }

  return res
}

func printMatrix(_ matrix: [Double], n: Int) {
  for i in 0..<n {
    var line = ""
    for j in 0..<n {
      if j > 0 { line += ", " }
      let s = String(format: "%.5f", matrix[i * n + j])
      line += String(repeating: " ", count: max(0, 9 - s.count)) + s
    }
    print(line)
  }
}

let m1: [Double] = [25.0, 15.0, -5.0,
                    15.0, 18.0,  0.0,
                    -5.0,  0.0, 11.0]
let res1 = cholesky(matrix: m1, n: 3)

let m2: [Double] = [18.0, 22.0,  54.0,  42.0,
                    22.0, 70.0,  86.0,  62.0,
                    54.0, 86.0, 174.0, 134.0,
                    42.0, 62.0, 134.0, 106.0]
let res2 = cholesky(matrix: m2, n: 4)

print("Test 1: ")
printMatrix(m1, n: 3)
print()
print("Lower Cholesky 1: ")
printMatrix(res1, n: 3)
print()
print("Test 2: ")
printMatrix(m2, n: 4)
print()
print("Lower Cholesky 2: ")
printMatrix(res2, n: 4)
