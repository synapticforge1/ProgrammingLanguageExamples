// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Vector2 {
    var x: Double
    var y: Double
}

struct Projection {
    var min: Double
    var max: Double
}

struct Rectangle {
    var x: Double
    var y: Double
    var w: Double
    var h: Double
}

func dot(_ v1: Vector2, _ v2: Vector2) -> Double {
    return v1.x * v2.x + v1.y * v2.y
}

func getAxes(_ poly: [[Double]]) -> [Vector2] {
    var axes: [Vector2] = []
    for i in 0..<poly.count {
        let vector1 = Vector2(x: poly[i][0], y: poly[i][1])
        let j = (i + 1 == poly.count) ? 0 : i + 1
        let vector2 = Vector2(x: poly[j][0], y: poly[j][1])
        let edge = Vector2(x: vector1.x - vector2.x, y: vector1.y - vector2.y)
        axes.append(Vector2(x: -edge.y, y: edge.x))
    }
    return axes
}

func projectOntoAxis(_ poly: [[Double]], _ axis: Vector2) -> Projection {
    var minVal = dot(axis, Vector2(x: poly[0][0], y: poly[0][1]))
    var maxVal = minVal
    for i in 1..<poly.count {
        let p = dot(axis, Vector2(x: poly[i][0], y: poly[i][1]))
        if p < minVal {
            minVal = p
        } else if p > maxVal {
            maxVal = p
        }
    }
    return Projection(min: minVal, max: maxVal)
}

func projectionsOverlap(_ proj1: Projection, _ proj2: Projection) -> Bool {
    return !(proj1.max < proj2.min || proj2.max < proj1.min)
}

func rectToPolygon(_ r: Rectangle) -> [[Double]] {
    return [
        [r.x, r.y],
        [r.x, r.y + r.h],
        [r.x + r.w, r.y + r.h],
        [r.x + r.w, r.y],
    ]
}

func polygonOverlapsRect(_ poly1: [[Double]], _ rect: Rectangle) -> Bool {
    let poly2 = rectToPolygon(rect)
    for axes in [getAxes(poly1), getAxes(poly2)] {
        for axis in axes {
            if !projectionsOverlap(projectOntoAxis(poly1, axis), projectOntoAxis(poly2, axis)) {
                return false
            }
        }
    }
    return true
}

// all coordinates here are whole numbers, printed as integers
func polyString(_ poly: [[Double]]) -> String {
    let parts = poly.map { "{\(Int($0[0])), \(Int($0[1]))}" }
    return "{ " + parts.joined(separator: ", ") + " }"
}

func pyBool(_ b: Bool) -> String {
    return b ? "True" : "False"
}

let poly: [[Double]] = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]]
let rect1 = Rectangle(x: 4, y: 0, w: 2, h: 2)
let rect2 = Rectangle(x: 1, y: 0, w: 8, h: 2)

print("poly = \(polyString(poly)),   rect1 = \(polyString(rectToPolygon(rect1)))   =>   poly and rect1 overlap? \(pyBool(polygonOverlapsRect(poly, rect1)))")
print("poly = \(polyString(poly)),   rect2 = \(polyString(rectToPolygon(rect2)))   =>   poly and rect2 overlap? \(pyBool(polygonOverlapsRect(poly, rect2)))")
