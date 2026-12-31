// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func isqrt(_ n: Int) -> Int {
    var r = Int(Double(n).squareRoot())
    while r * r > n { r -= 1 }
    while (r + 1) * (r + 1) <= n { r += 1 }
    return r
}

// The sorted triples (a <= b <= c) of sides 1...n with a*a + b*b + coeff*a*b == c*c, lowest first.
func triples(_ n: Int, _ coeff: Int) -> [[Int]] {
    var found: [[Int]] = []
    for a in 1...n {
        for b in 1...a {
            let c2 = a * a + b * b + coeff * a * b
            let c = isqrt(c2)
            if c <= n && c * c == c2 {
                found.append([a, b, c].sorted())
            }
        }
    }
    return found.sorted { $0.lexicographicallyPrecedes($1) }
}

print("Integer triangular triples for sides 1..13:")
let angles = [90, 60, 120]
let coeffs = [0, -1, 1]
for i in 0..<3 {
    let t = triples(13, coeffs[i])
    let pad = String(repeating: " ", count: 3 - String(angles[i]).count)
    print("  \(pad)\(angles[i]) degrees has \(t.count) solutions:")
    print("    [" + t.map { "(\($0[0]), \($0[1]), \($0[2]))" }.joined(separator: ", ") + "]")
}
let t60 = triples(10000, -1)
print("Extra credit: \(t60.filter { $0[0] != $0[1] || $0[1] != $0[2] }.count)")
