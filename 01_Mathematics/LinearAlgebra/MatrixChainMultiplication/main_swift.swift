// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
func aux(_ n: Int, _ k: Int) -> [String] {
    var r: [String] = []
    if n == 1 {
        r.append("\(k)")
    } else if n == 2 {
        r.append("[\(k), \(k + 1)]")
    } else {
        for i in 1..<n {
            for u in aux(i, k) {
                for v in aux(n - i, k + i) {
                    r.append("[\(u), \(v)]")
                }
            }
        }
    }
    return r
}

func order(_ s: [[Int]], _ i: Int, _ j: Int) -> String {
    if i == j { return String(UnicodeScalar(UInt8(i + 65))) }
    return "(" + order(s, i, s[i][j]) + order(s, s[i][j] + 1, j) + ")"
}

for u in aux(4, 0) { print(u) }
print("")
let lists: [[Int]] = [
    [5, 6, 3, 1],
    [1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2],
    [1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10],
]
for dims in lists {
    let n = dims.count - 1
    var m = Array(repeating: Array(repeating: 0, count: n), count: n)
    var s = Array(repeating: Array(repeating: 0, count: n), count: n)
    for len in 1..<max(n, 1) {
        for i in 0..<(n - len) {
            let j = i + len
            m[i][j] = Int(Int32.max)
            for k in i..<j {
                let cost = m[i][k] + m[k + 1][j] + dims[i] * dims[k + 1] * dims[j + 1]
                if cost < m[i][j] {
                    m[i][j] = cost
                    s[i][j] = k
                }
            }
        }
    }
    print("Dims  : [\(dims.map { String($0) }.joined(separator: ", "))]")
    print("Order : \(order(s, 0, n - 1))")
    print("Cost  : \(m[0][n - 1])")
    print("")
}
