// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Transliterated from main_rs.rs (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
import Foundation

typealias Matrix = [[Double]]

func transpose(_ matrix: Matrix) -> Matrix {
    return matrix[0].indices.map { j in matrix.map { row in row[j] } }
}

func matrixMultiply(_ a: Matrix, _ b: Matrix) -> Matrix {
    var result = Matrix(repeating: [Double](repeating: 0.0, count: b[0].count), count: a.count)
    for i in 0..<a.count {
        for j in 0..<b[0].count {
            for k in 0..<b.count {
                result[i][j] += a[i][k] * b[k][j]
            }
        }
    }
    return result
}

func inverse(_ matrix: Matrix) -> Matrix {
    let n = matrix.count
    var augmented = matrix.enumerated().map { (i, row) in
        row + (0..<n).map { $0 == i ? 1.0 : 0.0 }
    }

    // Gaussian elimination
    for i in 0..<n {
        var maxEl = abs(augmented[i][i])
        var maxRow = i
        for k in (i + 1)..<n where abs(augmented[k][i]) > maxEl {
            maxEl = abs(augmented[k][i])
            maxRow = k
        }

        augmented.swapAt(i, maxRow)

        for k in (i + 1)..<n {
            let factor = augmented[k][i] / augmented[i][i]
            for j in i..<(2 * n) {
                augmented[k][j] -= factor * augmented[i][j]
            }
        }
    }

    // Back substitution
    for i in (0..<n).reversed() {
        for j in (0..<i).reversed() {
            let factor = augmented[j][i] / augmented[i][i]
            for k in (i..<(2 * n)).reversed() {
                augmented[j][k] -= factor * augmented[i][k]
            }
        }
        let divisor = augmented[i][i]
        for j in i..<(2 * n) {
            augmented[i][j] /= divisor
        }
    }

    return augmented.map { Array($0[n...]) }
}

let height = [
    1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, 1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83,
]
let weight = [
    52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93, 61.29, 63.11, 64.47, 66.28, 68.10, 69.92,
    72.19, 74.46,
]

// X matrix: [1.0, h, h^2]
let x = height.map { [1.0, $0, $0 * $0] }
// y matrix: [w]
let y = weight.map { [$0] }

let xt = transpose(x)
let xtx = matrixMultiply(xt, x)
let xtxInv = inverse(xtx)
let xtxInvXt = matrixMultiply(xtxInv, xt)
let result = matrixMultiply(xtxInvXt, y)

print("[" + result.flatMap { $0 }.map { String(format: "%.4f", $0) }.joined(separator: " ") + "]")
