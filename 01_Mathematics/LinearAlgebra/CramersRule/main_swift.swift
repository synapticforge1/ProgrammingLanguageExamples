// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// each value rounded to 14 significant digits (D74): %.14g rounds an exact tie to the even digit; ".0" on a whole number
func fmt(_ x: Double) -> String {
    let s = String(format: "%.14g", x)
    return s.contains(".") || s.contains("e") ? s : s + ".0"
}

func johnsonTrotter(_ n: Int) -> ([[Int]], [Int]) {
    var p = Array(0..<n)  // permutation
    var q = Array(0..<n)  // inverse permutation
    var d = [Int](repeating: -1, count: n)  // direction = 1 or -1
    var sign = 1
    var perms: [[Int]] = []
    var signs: [Int] = []

    func permute(_ k: Int) {
        if k >= n {
            perms.append(p)
            signs.append(sign)
            sign *= -1
            return
        }
        permute(k + 1)
        for _ in 0..<k {
            let z = p[q[k] + d[k]]
            p[q[k]] = z
            p[q[k] + d[k]] = k
            q[z] = q[k]
            q[k] += d[k]
            permute(k + 1)
        }
        d[k] *= -1
    }

    permute(0)
    return (perms, signs)
}

func determinant(_ m: [[Double]]) -> Double {
    let (sigmas, signs) = johnsonTrotter(m.count)
    var sum = 0.0
    for (i, sigma) in sigmas.enumerated() {
        var prod = 1.0
        for (j, s) in sigma.enumerated() {
            prod *= m[j][s]
        }
        sum += Double(signs[i]) * prod
    }
    return sum
}

func cramer(_ m: [[Double]], _ d: [Double]) -> [Double] {
    let divisor = determinant(m)
    let n = m.count
    var numerators = [[[Double]]](repeating: m, count: n)
    var v = [Double](repeating: 0.0, count: n)
    for i in 0..<n {
        for j in 0..<n {
            numerators[i][j][i] = d[j]
        }
    }
    for i in 0..<n {
        v[i] = determinant(numerators[i]) / divisor
    }
    return v
}

let m: [[Double]] = [
    [2.0, -1.0, 5.0, 1.0],
    [3.0, 2.0, 2.0, -6.0],
    [1.0, 3.0, 3.0, -1.0],
    [5.0, -2.0, -3.0, 3.0],
]
let d: [Double] = [-3.0, -32.0, -47.0, 49.0]
let r = cramer(m, d)
print("w = \(fmt(r[0])), x = \(fmt(r[1])), y = \(fmt(r[2])), z = \(fmt(r[3]))")
