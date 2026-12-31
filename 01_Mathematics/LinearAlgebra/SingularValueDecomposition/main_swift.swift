// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One-sided Jacobi method, needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74).
import Foundation

// each value rounded to 14 significant digits (D74): %.14g rounds an exact tie to the even digit; ".0" on a whole number
func fmt(_ x: Double) -> String {
    let s = String(format: "%.14g", x)
    return s.contains(".") || s.contains("e") ? s : s + ".0"
}

func rowText(_ r: [Double]) -> String {
    return "[" + r.map(fmt).joined(separator: ", ") + "]"
}

func zeros(_ r: Int, _ c: Int) -> [[Double]] {
    return [[Double]](repeating: [Double](repeating: 0.0, count: c), count: r)
}

// a = u * diag(sigma) * vt
func svd(_ a: [[Double]]) -> ([[Double]], [Double], [[Double]]) {
    let m = a.count, n = a[0].count
    var w = a
    var v = zeros(n, n)
    for i in 0..<n { v[i][i] = 1.0 }
    for _ in 0..<100 {
        var off = 0.0
        for p in 0..<(n - 1) {
            for q in (p + 1)..<n {
                var alpha = 0.0, beta = 0.0, gamma = 0.0
                for i in 0..<m {
                    alpha += w[i][p] * w[i][p]
                    beta += w[i][q] * w[i][q]
                    gamma += w[i][p] * w[i][q]
                }
                off = max(off, abs(gamma))
                if alpha == 0.0 || beta == 0.0 || abs(gamma) <= 1e-14 * (alpha * beta).squareRoot() { continue }
                let zeta = (beta - alpha) / (2.0 * gamma)
                let t = copysign(1.0 / (abs(zeta) + (1.0 + zeta * zeta).squareRoot()), zeta)
                let c = 1.0 / (1.0 + t * t).squareRoot()
                let s = c * t
                for i in 0..<m {
                    let wp = w[i][p], wq = w[i][q]
                    w[i][p] = c * wp - s * wq
                    w[i][q] = s * wp + c * wq
                }
                for i in 0..<n {
                    let vp = v[i][p], vq = v[i][q]
                    v[i][p] = c * vp - s * vq
                    v[i][q] = s * vp + c * vq
                }
            }
        }
        if off < 1e-13 { break }
    }
    var sg = [Double](repeating: 0.0, count: n)
    var uu = zeros(m, n)
    for j in 0..<n {
        var norm = 0.0
        for i in 0..<m { norm += w[i][j] * w[i][j] }
        sg[j] = norm.squareRoot()
        if sg[j] > 0.0 {
            for i in 0..<m { uu[i][j] = w[i][j] / sg[j] }
        }
    }
    // order of the columns by singular value, descending (insertion sort, stable)
    var order: [Int] = []
    for j in 0..<n {
        var k = order.count
        while k > 0 && sg[order[k - 1]] < sg[j] { k -= 1 }
        order.insert(j, at: k)
    }
    var u = zeros(m, n), vt = zeros(n, n)
    var sigma = [Double](repeating: 0.0, count: n)
    for nj in 0..<n {
        let oj = order[nj]
        sigma[nj] = sg[oj]
        for i in 0..<m { u[i][nj] = uu[i][oj] }
        for i in 0..<n { vt[nj][i] = v[i][oj] }
    }
    for j in 0..<n {
        var first = 0.0
        for i in 0..<m {
            if abs(u[i][j]) > 1e-9 { first = u[i][j]; break }
        }
        if first < 0.0 {
            for i in 0..<m { u[i][j] = -u[i][j] }
            for i in 0..<n { vt[j][i] = -vt[j][i] }
        }
    }
    return (u, sigma, vt)
}

let data: [[[Double]]] = [
    [[3, 0], [4, 5]],
    [[1, 2], [4, 5], [5, 3]],
]
for (idx, a) in data.enumerated() {
    let m = a.count, n = a[0].count
    let (u, sigma, vt) = svd(a)
    if idx > 0 { print("") }
    print("A (\(m) x \(n)):")
    for r in a { print(rowText(r)) }
    print("\nU Factor:")
    for r in u { print(rowText(r)) }
    print("\nSingular Values:")
    print(rowText(sigma))
    print("\nVT Factor:")
    for r in vt { print(rowText(r)) }
    var err = 0.0
    for i in 0..<m {
        for j in 0..<n {
            var sum = 0.0
            for k in 0..<n { sum += u[i][k] * sigma[k] * vt[k][j] }
            err = max(err, abs(sum - a[i][j]))
        }
    }
    print("\nU * Sigma * VT reproduces A: " + (err < 1e-12 ? "yes" : "no"))
}
