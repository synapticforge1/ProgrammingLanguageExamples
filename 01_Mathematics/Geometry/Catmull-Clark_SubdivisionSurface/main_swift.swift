// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
import Foundation

// each value rounded to 14 significant digits (D74): %.14g rounds an exact tie to the even digit; ".0" on a whole number; zero prints as 0.0
func fmt(_ x: Double) -> String {
    if x == 0 { return "0.0" }
    let s = String(format: "%.14g", x)
    return s.contains(".") || s.contains("e") ? s : s + ".0"
}

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
func subdivide(_ pts: [[Double]], _ faces: [[Int]]) -> ([[Double]], [[Int]]) {
    let np = pts.count
    let nf = faces.count

    // face point: average of the face's points
    var fp = [[Double]](repeating: [0.0, 0.0, 0.0], count: nf)
    for f in 0..<nf {
        for j in 0..<3 {
            var s = 0.0
            for k in 0..<4 { s += pts[faces[f][k]][j] }
            fp[f][j] = s / 4
        }
    }

    // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    var keys: [Int] = []
    for f in 0..<nf {
        for k in 0..<4 {
            let a = faces[f][k]
            let b = faces[f][(k + 1) % 4]
            keys.append((min(a, b) * 1000 + max(a, b)) * 1000 + f)
        }
    }
    keys.sort()
    var elo: [Int] = [], ehi: [Int] = []
    var ec: [[Double]] = [], ep: [[Double]] = []
    var i = 0
    while i < keys.count {
        let lo = keys[i] / 1000000
        let hi = keys[i] / 1000 % 1000
        let f1 = keys[i] % 1000
        var f2 = f1
        if i + 1 < keys.count && keys[i + 1] / 1000 == keys[i] / 1000 {
            f2 = keys[i + 1] % 1000
            i += 2
        } else {
            i += 1
        }
        var c = [0.0, 0.0, 0.0]
        var p = [0.0, 0.0, 0.0]
        for j in 0..<3 {
            let s = pts[lo][j] + pts[hi][j]
            c[j] = s / 2
            let t = fp[f1][j] + fp[f2][j]
            let cfp = t / 2
            let u = c[j] + cfp
            p[j] = u / 2
        }
        elo.append(lo)
        ehi.append(hi)
        ec.append(c)
        ep.append(p)
    }
    let ne = elo.count

    // sums of the face points and of the edge centers around each point
    var tf = [[Double]](repeating: [0.0, 0.0, 0.0], count: np)
    var te = [[Double]](repeating: [0.0, 0.0, 0.0], count: np)
    var cf = [Int](repeating: 0, count: np)
    var ce = [Int](repeating: 0, count: np)
    for f in 0..<nf {
        for k in 0..<4 {
            let v = faces[f][k]
            for j in 0..<3 { tf[v][j] = tf[v][j] + fp[f][j] }
            cf[v] += 1
        }
    }
    for e in 0..<ne {
        for v in [elo[e], ehi[e]] {
            for j in 0..<3 { te[v][j] = te[v][j] + ec[e][j] }
            ce[v] += 1
        }
    }

    // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    var newP: [[Double]] = []
    for v in 0..<np {
        let n = Double(cf[v])
        let m1 = (n - 3.0) / n
        let m2 = 1.0 / n
        let m3 = 2.0 / n
        var q = [0.0, 0.0, 0.0]
        for j in 0..<3 {
            let afp = tf[v][j] / Double(cf[v])
            let ame = te[v][j] / Double(ce[v])
            let p1 = pts[v][j] * m1
            let p2 = afp * m2
            let p3 = ame * m3
            let p4 = p1 + p2
            q[j] = p4 + p3
        }
        newP.append(q)
    }
    newP += fp
    newP += ep

    // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    var newF: [[Int]] = []
    for f in 0..<nf {
        var q = [0, 0, 0, 0]
        var ed = [-1, -1, -1, -1]
        for k in 0..<4 {
            let a = faces[f][k]
            let b = faces[f][(k + 1) % 4]
            let lo = min(a, b)
            let hi = max(a, b)
            q[k] = a
            for e in 0..<ne {
                if elo[e] == lo && ehi[e] == hi {
                    ed[k] = np + nf + e
                    break
                }
            }
        }
        for k in 0..<4 {
            newF.append([q[k], ed[k], np + f, ed[(k + 3) % 4]])
        }
    }
    return (newP, newF)
}

var points: [[Double]] = [
    [-1.0, 1.0, 1.0], [-1.0, -1.0, 1.0], [1.0, -1.0, 1.0], [1.0, 1.0, 1.0],
    [1.0, -1.0, -1.0], [1.0, 1.0, -1.0], [-1.0, -1.0, -1.0], [-1.0, 1.0, -1.0],
]
var faces: [[Int]] = [
    [0, 1, 2, 3], [3, 2, 4, 5], [5, 4, 6, 7], [7, 0, 3, 5], [7, 6, 1, 0], [6, 1, 2, 4],
]
print("Catmull-Clark subdivision of a cube, 2 iterations")
for it in 1...2 {
    (points, faces) = subdivide(points, faces)
    print("iteration \(it): \(points.count) points, \(faces.count) faces")
}
print("points")
for (i, p) in points.enumerated() {
    print("\(i) \(fmt(p[0])) \(fmt(p[1])) \(fmt(p[2]))")
}
print("faces")
for (i, f) in faces.enumerated() {
    print("\(i) \(f[0]) \(f[1]) \(f[2]) \(f[3])")
}
