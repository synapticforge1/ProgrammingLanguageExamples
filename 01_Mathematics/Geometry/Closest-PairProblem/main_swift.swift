// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (the Rosetta Code Swift solution is a divide-and-conquer search over random points, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
import Foundation

final class XY {
    let x: Double
    let y: Double
    var key: Int = 0
    init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
}

func distance(_ p1: XY, _ p2: XY) -> Double {
    let dx = p2.x - p1.x
    let dy = p2.y - p1.y
    return (dx * dx + dy * dy).squareRoot()
}

func closestPair(_ input: [XY]) -> (XY, XY)? {
    precondition(input.count >= 2, "2 points required")
    var s = input
    let scale = 100.0
    var dxi = 0.0
    var j = 1
    while true {
        let rp = j % s.count
        let xi = s[rp]
        dxi = 2 * scale
        for p in 0..<s.count where p != rp {
            let dq = distance(xi, s[p])
            if dq < dxi { dxi = dq }
        }
        let invB = 3 / dxi
        let mx = Int(scale * invB) + 1
        var hm = [Int: Int]()
        for p in s {
            let key = Int(p.x * invB) * mx + Int(p.y * invB)
            p.key = key
            hm[key, default: 0] += 1
        }
        var s2 = [XY]()
        let nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1]
        for p in s {
            var nn = 0
            for ofs in nx {
                nn += hm[p.key + ofs] ?? 0
                if nn > 1 {
                    s2.append(p)
                    break
                }
            }
        }
        if s2.isEmpty { break }
        s = s2
        j += 1
    }
    let invB2 = 1 / dxi
    let mx2 = Int(scale * invB2) + 1
    var hm2 = [Int: [Int]]()
    for i in 0..<s.count {
        let p = s[i]
        let key = Int(p.x * invB2) * mx2 + Int(p.y * invB2)
        p.key = key
        hm2[key, default: []].append(i)
    }
    var min = scale * 2
    var best: (XY, XY)? = nil
    let nx2 = [-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1]
    for ip in 0..<s.count {
        let p = s[ip]
        for ofs in nx2 {
            guard let cell = hm2[p.key + ofs] else { continue }
            for iq in cell where ip != iq {
                let d1 = distance(p, s[iq])
                if d1 < min {
                    min = d1
                    best = (p, s[iq])
                }
            }
        }
    }
    return best
}

var state = 1

func coord() -> Double {
    state = state * 48271 % 2147483647
    return Double(state % 100000000) / 1e6
}

let n = 20000
var points = [XY]()
for _ in 0..<n {
    let x = coord()
    let y = coord()
    points.append(XY(x, y))
}
if let (p1, p2) = closestPair(points) {
    print(String(format: "Point 1: {X: %.6f, Y: %.6f}", p1.x, p1.y))
    print(String(format: "Point 2: {X: %.6f, Y: %.6f}", p2.x, p2.y))
    print(String(format: "Distance: %.10f", distance(p1, p2)))
}
