// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
import Foundation

struct Spline { var c0: Double, c1: Double, c2: Double }
struct Curve { var x: Spline, y: Spline }

func bernsteinToSpower(_ b0: Double, _ b1: Double, _ b2: Double) -> Spline {
    return Spline(c0: b0, c1: (2 * b1) - b0 - b2, c2: b2)
}

func splinePortion(_ s: Spline, _ t0: Double, _ t1: Double) -> Spline {
    let t0t0 = t0 * t0
    let t0t1 = t0 * t1
    let t1t1 = t1 * t1
    let c2p1m0 = s.c2 + s.c1 - s.c0
    return Spline(
        c0: s.c0 + (c2p1m0 * t0) - (s.c1 * t0t0),
        c1: (s.c1 * t1t1) - (2 * s.c1 * t0t1) + (s.c1 * t0t0),
        c2: s.c0 + (c2p1m0 * t1) - (s.c1 * t1t1))
}

func curvePortion(_ c: Curve, _ t0: Double, _ t1: Double) -> Curve {
    return Curve(x: splinePortion(c.x, t0, t1), y: splinePortion(c.y, t0, t1))
}

func flatEnough(_ c: Curve, _ tol: Double) -> Bool {
    let dx = c.x.c2 - c.x.c0
    let dy = c.y.c2 - c.y.c0
    let errorSquared = 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1))
    let lengthSquared = (dx * dx) + (dy * dy)
    return errorSquared <= lengthSquared * tol * tol
}

func testLineSegmentIntersection(_ ax0: Double, _ ax1: Double, _ ay0: Double, _ ay1: Double,
                                 _ bx0: Double, _ bx1: Double, _ by0: Double, _ by1: Double) -> (Double, Double)? {
    let anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0)
    let bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0)
    let denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0))
    let ta = anumer / denom
    let tb = bnumer / denom
    if 0 <= ta && ta <= 1 && 0 <= tb && tb <= 1 {
        return (((1 - ta) * ax0) + (ta * ax1), ((1 - ta) * ay0) + (ta * ay1))
    }
    return nil
}

func tooClose(_ x: Double, _ y: Double, _ pts: [(Double, Double)], _ spacing: Double) -> Bool {
    for p in pts {
        if abs(x - p.0) < spacing && abs(y - p.1) < spacing { return true }
    }
    return false
}

func recursion(_ tp0: Double, _ tp1: Double, _ tq0: Double, _ tq1: Double, _ P: Curve, _ Q: Curve,
               _ tol: Double, _ spacing: Double, _ maxPoints: Int, _ pts: inout [(Double, Double)]) {
    if pts.count == maxPoints {
        return
    } else if !flatEnough(curvePortion(P, tp0, tp1), tol) {
        let tpHalf = (0.5 * tp0) + (0.5 * tp1)
        if !flatEnough(curvePortion(Q, tq0, tq1), tol) {
            let tqHalf = (0.5 * tq0) + (0.5 * tq1)
            recursion(tp0, tpHalf, tq0, tqHalf, P, Q, tol, spacing, maxPoints, &pts)
            recursion(tp0, tpHalf, tqHalf, tq1, P, Q, tol, spacing, maxPoints, &pts)
            recursion(tpHalf, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, &pts)
            recursion(tpHalf, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, &pts)
        } else {
            recursion(tp0, tpHalf, tq0, tq1, P, Q, tol, spacing, maxPoints, &pts)
            recursion(tpHalf, tp1, tq0, tq1, P, Q, tol, spacing, maxPoints, &pts)
        }
    } else if !flatEnough(curvePortion(Q, tq0, tq1), tol) {
        let tqHalf = (0.5 * tq0) + (0.5 * tq1)
        recursion(tp0, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, &pts)
        recursion(tp0, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, &pts)
    } else {
        let p1 = curvePortion(P, tp0, tp1)
        let q1 = curvePortion(Q, tq0, tq1)
        if let xy = testLineSegmentIntersection(p1.x.c0, p1.x.c2, p1.y.c0, p1.y.c2,
                                                q1.x.c0, q1.x.c2, q1.y.c0, q1.y.c2),
           !tooClose(xy.0, xy.1, pts, spacing) {
            pts.append(xy)
        }
    }
}

let P = Curve(x: bernsteinToSpower(-1, 0, 1), y: bernsteinToSpower(0, 10, 0))
let Q = Curve(x: bernsteinToSpower(2, -8, 2), y: bernsteinToSpower(1, 2, 3))
let flatnessTolerance = 0.001
let pointSpacing = 0.000001 // max norm minimum spacing
let maxPoints = 10
var pts: [(Double, Double)] = []
recursion(0, 1, 0, 1, P, Q, flatnessTolerance, pointSpacing, maxPoints, &pts)
for p in pts {
    print(String(format: "(%.6f, %.6f)", p.0, p.1))
}
