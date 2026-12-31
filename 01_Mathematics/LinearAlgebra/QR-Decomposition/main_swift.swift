// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

typealias Mat = [[Double]]

func zeros(_ m: Int, _ n: Int) -> Mat { Array(repeating: Array(repeating: 0.0, count: n), count: m) }

func eye(_ n: Int) -> Mat {
    var a = zeros(n, n)
    for i in 0..<n { a[i][i] = 1.0 }
    return a
}

func matmul(_ a: Mat, _ b: Mat) -> Mat {
    var c = zeros(a.count, b[0].count)
    for i in 0..<a.count {
        for j in 0..<b[0].count {
            for k in 0..<b.count { c[i][j] += a[i][k] * b[k][j] }
        }
    }
    return c
}

// H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
func makeHouseholder(_ a: [Double]) -> Mat {
    var s = 0.0
    for x in a { s += x * x }
    let norm = s.squareRoot()
    let d = a[0] + (a[0] >= 0 ? norm : -norm)
    var v = a.map { $0 / d }
    v[0] = 1.0
    var vv = 0.0
    for x in v { vv += x * x }
    var h = eye(a.count)
    for i in 0..<a.count {
        for j in 0..<a.count { h[i][j] -= (2 / vv) * v[i] * v[j] }
    }
    return h
}

func qr(_ a0: Mat) -> (Mat, Mat) {
    let m = a0.count
    let n = a0[0].count
    var a = a0
    var q = eye(m)
    for i in 0..<(n - (m == n ? 1 : 0)) {
        var h = eye(m)
        let sub = makeHouseholder((i..<m).map { a[$0][i] })
        for r in 0..<(m - i) {
            for c in 0..<(m - i) { h[i + r][i + c] = sub[r][c] }
        }
        q = matmul(q, h)
        a = matmul(h, a)
    }
    return (q, a)
}

func lsqr(_ a: Mat, _ b: [Double]) -> [Double] {
    let (q, r) = qr(a)
    let n = r[0].count
    var qtb = [Double](repeating: 0.0, count: n)
    for i in 0..<n {
        var s = 0.0
        for k in 0..<q.count { s += q[k][i] * b[k] }
        qtb[i] = s
    }
    var x = [Double](repeating: 0.0, count: n)
    for i in stride(from: n - 1, through: 0, by: -1) {
        var s = 0.0
        for j in (i + 1)..<n { s += r[i][j] * x[j] }
        x[i] = (qtb[i] - s) / r[i][i]
    }
    return x
}

func polyfit(_ x: [Double], _ y: [Double], _ n: Int) -> [Double] {
    var a = zeros(x.count, n + 1)
    for i in 0..<x.count {
        var p = 1.0
        for j in 0...n {
            a[i][j] = p
            p *= x[i]
        }
    }
    return lsqr(a, y)
}

// Python repr of round(x, 6); -0.0 shows as 0.0
func fmt(_ x: Double) -> String {
    var s = String(format: "%.6f", x)
    while s.hasSuffix("0") && !s.hasSuffix(".0") { s.removeLast() }
    return s == "-0.0" ? "0.0" : s
}

func show(_ m: Mat) {
    for row in m { print("[" + row.map(fmt).joined(separator: " ") + "]") }
}

let a: Mat = [[12, -51, 4], [6, 167, -68], [-4, 24, -41]]
let (q, r) = qr(a)
print("q:")
show(q)
print("r:")
show(r)

let x: [Double] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
let y: [Double] = [1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321]
print("\npolyfit:")
show([polyfit(x, y, 2)])
