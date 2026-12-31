// Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
// Transliterated from main_py.py (Rosetta Code has no Swift solution), with the determinant written out as the 2D formula of the RC C solution (the same value as numpy's 3x3 one for these inputs). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A triangle is six numbers: x1, y1, x2, y2, x3, y3. The eight cases are those of main_py.py; each prints the result, then the expected result.
import Foundation

typealias Tri = [Double]

func det2D(_ t: Tri) -> Double {
    return t[0] * (t[3] - t[5]) + t[2] * (t[5] - t[1]) + t[4] * (t[1] - t[3])
}

// Triangles must be expressed anti-clockwise: swap the 2nd and 3rd points when allowed, else fail
func checkTriWinding(_ t: inout Tri, _ allowReversed: Bool) -> Bool {
    if det2D(t) < 0.0 {
        if !allowReversed { return false }
        let x = t[2], y = t[3]
        t[2] = t[4]; t[3] = t[5]
        t[4] = x; t[5] = y
    }
    return true
}

// Points on the boundary are considered as colliding when onBoundary, else they are not
func chkEdge(_ t: Tri, _ eps: Double, _ onBoundary: Bool) -> Bool {
    return onBoundary ? det2D(t) < eps : det2D(t) <= eps
}

func triTri2D(_ a1: Tri, _ a2: Tri, eps: Double = 0.0, allowReversed: Bool = false, onBoundary: Bool = true) -> Bool {
    var t1 = a1
    var t2 = a2
    if !checkTriWinding(&t1, allowReversed) || !checkTriWinding(&t2, allowReversed) { return false }

    // For each edge E of one triangle, if all points of the other lie on the external side of E the triangles do not collide.
    for (a, b) in [(t1, t2), (t2, t1)] {
        for i in 0..<3 {
            let j = (i + 1) % 3
            var all = true
            for k in 0..<3 {
                let e: Tri = [a[2 * i], a[2 * i + 1], a[2 * j], a[2 * j + 1], b[2 * k], b[2 * k + 1]]
                if !chkEdge(e, eps, onBoundary) { all = false }
            }
            if all { return false }
        }
    }
    return true
}

func show(_ got: Bool, _ expected: Bool) {
    print(got ? "True" : "False", expected ? "True" : "False")
}

show(triTri2D([0, 0, 5, 0, 0, 5], [0, 0, 5, 0, 0, 6]), true)
show(triTri2D([0, 0, 0, 5, 5, 0], [0, 0, 0, 6, 5, 0], allowReversed: true), true)
show(triTri2D([0, 0, 5, 0, 0, 5], [-10, 0, -5, 0, -1, 6]), false)
show(triTri2D([0, 0, 5, 0, 2.5, 5], [0, 4, 2.5, -1, 5, 4]), true)
show(triTri2D([0, 0, 1, 1, 0, 2], [2, 1, 3, 0, 3, 2]), false)
show(triTri2D([0, 0, 1, 1, 0, 2], [2, 1, 3, -2, 3, 4]), false)
// Barely touching
show(triTri2D([0, 0, 1, 0, 0, 1], [1, 0, 2, 0, 1, 1], onBoundary: true), true)
show(triTri2D([0, 0, 1, 0, 0, 1], [1, 0, 2, 0, 1, 1], onBoundary: false), false)
