// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

typealias Matrix = [[Double]]

func matrixMultiply(_ a: Matrix, _ b: Matrix) -> Matrix {
    let rows1 = a.count, cols1 = a[0].count
    let rows2 = b.count, cols2 = b[0].count
    precondition(cols1 == rows2, "Matrix dimensions do not match for multiplication")
    var result = Matrix(repeating: [Double](repeating: 0.0, count: cols2), count: rows1)
    for i in 0..<rows1 {
        for j in 0..<cols2 {
            for k in 0..<rows2 {
                result[i][j] += a[i][k] * b[k][j]
            }
        }
    }
    return result
}

func pivotize(_ m: Matrix) -> Matrix {
    let n = m.count
    var im = Matrix(repeating: [Double](repeating: 0.0, count: n), count: n)
    for i in 0..<n { im[i][i] = 1.0 }
    for i in 0..<n {
        var maxVal = m[i][i]
        var row = i
        for j in i..<n {
            if m[j][i] > maxVal {
                maxVal = m[j][i]
                row = j
            }
        }
        if i != row {
            im.swapAt(i, row)
        }
    }
    return im
}

func lu(_ a: Matrix) -> (Matrix, Matrix, Matrix) {
    let n = a.count
    var l = Matrix(repeating: [Double](repeating: 0.0, count: n), count: n)
    var u = Matrix(repeating: [Double](repeating: 0.0, count: n), count: n)
    let p = pivotize(a)
    let a2 = matrixMultiply(p, a)

    for j in 0..<n {
        l[j][j] = 1.0
        for i in 0..<(j + 1) {
            var s1 = 0.0
            for k in 0..<i { s1 += u[k][j] * l[i][k] }
            u[i][j] = a2[i][j] - s1
        }
        for i in j..<n {
            var s2 = 0.0
            for k in 0..<j { s2 += u[k][j] * l[i][k] }
            l[i][j] = (a2[i][j] - s2) / u[j][j]
        }
    }
    return (l, u, p)
}

// the title, then each row as "[ a  b  c ]" with every value formatted by fmt (a printf pattern)
func printMatrix(_ title: String, _ m: Matrix, _ fmt: String) {
    print("\n\(title)")
    for row in m {
        print("[ " + row.map { String(format: fmt, $0) }.joined(separator: "  ") + " ]")
    }
}

let a1: Matrix = [[1, 3, 5], [2, 4, 7], [1, 1, 0]]
let (l1, u1, p1) = lu(a1)
print("EXAMPLE 1:-")
printMatrix("A:", a1, "%1.0f")
printMatrix("L:", l1, "%7.5f")
printMatrix("U:", u1, "%8.5f")
printMatrix("P:", p1, "%1.0f")

let a2: Matrix = [[11, 9, 24, 2], [1, 5, 2, 6], [3, 17, 18, 1], [2, 5, 7, 1]]
let (l2, u2, p2) = lu(a2)
print("\nEXAMPLE 2:-")
printMatrix("A:", a2, "%2.0f")
printMatrix("L:", l2, "%7.5f")
printMatrix("U:", u2, "%8.5f")
printMatrix("P:", p2, "%1.0f")
