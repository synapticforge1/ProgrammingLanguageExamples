// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (the Rosetta Code Swift solution uses a different elimination, whose last digits differ, so every language follows main_py.py). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
import Foundation

// each value rounded to 14 significant digits (D74): %.14g rounds an exact tie to the even digit; ".0" on a whole number
func fmt(_ x: Double) -> String {
    let s = String(format: "%.14g", x)
    return s.contains(".") || s.contains("e") ? s : s + ".0"
}

// Lower Upper Decomposition (in place); nil for a singular matrix
func ludcmp(_ A: inout [[Double]]) -> [Int]? {
    let n = A.count
    var idx = [Int](repeating: 0, count: n)  // Output vector with row permutations from partial pivoting
    var vv = [Double](repeating: 0, count: n)  // Scaling information
    for i in 0..<n {
        var max = 0.0
        for j in 0..<n {
            let temp = abs(A[i][j])
            if temp > max { max = temp }
        }
        if max == 0 { return nil }  // Singular Matrix!
        vv[i] = 1 / max  // Scaling
    }
    let tiny = 1e-20  // in case pivot element is zero
    var i = 0
    while true {
        for j in 0..<i {
            var sum = A[j][i]
            for k in 0..<j { sum -= A[j][k] * A[k][i] }
            A[j][i] = sum
        }
        var jmax = 0
        var max = 0.0
        for j in i..<n {
            var sum = A[j][i]
            for k in 0..<i { sum -= A[j][k] * A[k][i] }
            A[j][i] = sum
            let temp = vv[j] * abs(sum)
            if temp >= max {
                max = temp
                jmax = j
            }
        }
        if i <= jmax {
            for j in 0..<n {
                let temp = A[jmax][j]
                A[jmax][j] = A[i][j]
                A[i][j] = temp
            }
            vv[jmax] = vv[i]
        }
        idx[i] = jmax
        if i == n - 1 { break }
        var temp = A[i][i]
        if temp == 0 {
            temp = tiny
            A[i][i] = temp
        }
        temp = 1 / temp
        for j in (i + 1)..<n { A[j][i] *= temp }
        i += 1
    }
    return idx
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
func lubksb(_ A: [[Double]], _ idx: [Int], _ b: inout [Double]) {
    let n = idx.count
    var ii = -1
    for i in 0..<n {
        let ix = idx[i]
        var sum = b[ix]
        b[ix] = b[i]
        if ii > -1 {
            for j in ii..<i { sum -= A[i][j] * b[j] }
        } else if sum != 0 {
            ii = i
        }
        b[i] = sum
    }
    for i in stride(from: n - 1, through: 0, by: -1) {
        var sum = b[i]
        for j in (i + 1)..<n { sum -= A[i][j] * b[j] }
        b[i] = sum / A[i][i]
    }
}

var A: [[Double]] = [
    [1.00, 0.00, 0.00, 0.00, 0.00, 0.00],
    [1.00, 0.63, 0.39, 0.25, 0.16, 0.10],
    [1.00, 1.26, 1.58, 1.98, 2.49, 3.13],
    [1.00, 1.88, 3.55, 6.70, 12.62, 23.80],
    [1.00, 2.51, 6.32, 15.88, 39.90, 100.28],
    [1.00, 3.14, 9.87, 31.01, 97.41, 306.02],
]
var b: [Double] = [-0.01, 0.61, 0.91, 0.99, 0.60, 0.02]
if let idx = ludcmp(&A) {
    lubksb(A, idx, &b)
    print("[" + b.map(fmt).joined(separator: ", ") + "]")
}
