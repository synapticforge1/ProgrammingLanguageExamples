// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

typealias Matrix = [[Double]]

// reduced row echelon form, in place
func toReducedRowEchelonForm(_ m: inout Matrix) {
    var lead = 0
    let rowCount = m.count, colCount = m[0].count
    for r in 0..<rowCount {
        if colCount <= lead { return }
        var i = r
        while m[i][lead] == 0 {
            i += 1
            if rowCount == i {
                i = r
                lead += 1
                if colCount == lead { return }
            }
        }
        m.swapAt(i, r)
        let div = m[r][lead]
        if div != 0 {
            for j in 0..<colCount { m[r][j] /= div }
        }
        for k in 0..<rowCount where k != r {
            let mult = m[k][lead]
            for j in 0..<colCount { m[k][j] -= m[r][j] * mult }
        }
        lead += 1
    }
}

func inverse(_ m: Matrix) -> Matrix {
    let n = m.count
    precondition(m.allSatisfy { $0.count == n }, "Not a square matrix")
    var aug = Matrix(repeating: [Double](repeating: 0, count: 2 * n), count: n)
    for i in 0..<n {
        for j in 0..<n { aug[i][j] = m[i][j] }
        aug[i][i + n] = 1.0
    }
    toReducedRowEchelonForm(&aug)
    return aug.map { Array($0[n...]) }
}

func printf(_ m: Matrix, _ title: String) {
    print(title)
    print()
    let n = m.count
    for r in 0..<n {
        let vals = m[r].map { String(format: "%10.6f", $0) }.joined(separator: " ")
        print((r == 0 ? "[[" : " [") + vals + (r == n - 1 ? "]]" : "]"))
    }
    print()
}

let a: Matrix = [
    [1.0, 2.0, 3.0],
    [4.0, 1.0, 6.0],
    [7.0, 8.0, 9.0],
]
printf(inverse(a), "Inverse of A is :")

let b: Matrix = [
    [2.0, -1.0, 0.0],
    [-1.0, 2.0, -1.0],
    [0.0, -1.0, 2.0],
]
printf(inverse(b), "Inverse of B is :")
