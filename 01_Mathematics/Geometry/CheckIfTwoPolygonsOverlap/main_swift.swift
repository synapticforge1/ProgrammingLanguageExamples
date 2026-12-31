// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Vector2 {
    var x: Double
    var y: Double
}

func dot(_ v1: Vector2, _ v2: Vector2) -> Double {
    return v1.x * v2.x + v1.y * v2.y
}

func getAxes(_ poly: [[Double]]) -> [Vector2] {
    var axes: [Vector2] = []
    for i in 0..<poly.count {
        let v1 = poly[i]
        let j = (i + 1 == poly.count) ? 0 : i + 1
        let v2 = poly[j]
        let edge = Vector2(x: v1[0] - v2[0], y: v1[1] - v2[1])
        axes.append(Vector2(x: -edge.y, y: edge.x))
    }
    return axes
}

func projectOntoAxis(_ poly: [[Double]], _ axis: Vector2) -> (Double, Double) {
    var minProj = dot(axis, Vector2(x: poly[0][0], y: poly[0][1]))
    var maxProj = minProj
    for i in 1..<poly.count {
        let p = dot(axis, Vector2(x: poly[i][0], y: poly[i][1]))
        if p < minProj {
            minProj = p
        } else if p > maxProj {
            maxProj = p
        }
    }
    return (minProj, maxProj)
}

func projectionsOverlap(_ proj1: (Double, Double), _ proj2: (Double, Double)) -> Bool {
    if proj1.1 < proj2.0 || proj2.1 < proj1.0 { return false }
    return true
}

func polygonsOverlap(_ poly1: [[Double]], _ poly2: [[Double]]) -> Bool {
    for axis in getAxes(poly1) + getAxes(poly2) {
        let proj1 = projectOntoAxis(poly1, axis)
        let proj2 = projectOntoAxis(poly2, axis)
        if !projectionsOverlap(proj1, proj2) { return false }
    }
    return true
}

func polyStr(_ poly: [[Double]]) -> String {
    return "{" + poly.map { "{\(Int($0[0])), \(Int($0[1]))}" }.joined(separator: ", ") + "}"
}

func report(_ n1: String, _ p1: [[Double]], _ n2: String, _ p2: [[Double]]) {
    let r = polygonsOverlap(p1, p2) ? "True" : "False"
    print("\(n1) = \(polyStr(p1)), \n\(n2) = \(polyStr(p2)) \n=> \(n1) and \(n2) overlap? \(r)\n")
}

let poly1: [[Double]] = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]]
let poly2: [[Double]] = [[4, 0], [4, 2], [5, 4], [6, 2], [6, 0]]
let poly3: [[Double]] = [[1, 0], [1, 2], [5, 4], [9, 2], [9, 0]]

report("poly1", poly1, "poly2", poly2)
report("poly1", poly1, "poly3", poly3)
report("poly2", poly2, "poly3", poly3)
