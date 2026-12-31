// Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
// Transliterated from main_py.py (Rosetta Code has no Odin solution), with the determinant written out as the 2D formula of the RC C solution (the same value as numpy's 3x3 one for these inputs). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A triangle is six numbers: x1, y1, x2, y2, x3, y3. The eight cases are those of main_py.py; each prints the result, then the expected result.
package main

import "core:fmt"

Tri :: [6]f64

det2D :: proc(t: Tri) -> f64 {
	return t[0] * (t[3] - t[5]) + t[2] * (t[5] - t[1]) + t[4] * (t[1] - t[3])
}

// Triangles must be expressed anti-clockwise: swap the 2nd and 3rd points when allowed, else fail
checkTriWinding :: proc(t: ^Tri, allowReversed: bool) -> bool {
	if det2D(t^) < 0.0 {
		if !allowReversed {
			return false
		}
		x, y := t[2], t[3]
		t[2], t[3] = t[4], t[5]
		t[4], t[5] = x, y
	}
	return true
}

// Points on the boundary are considered as colliding when onBoundary, else they are not
chkEdge :: proc(t: Tri, eps: f64, onBoundary: bool) -> bool {
	if onBoundary {
		return det2D(t) < eps
	}
	return det2D(t) <= eps
}

triTri2D :: proc(a1, a2: Tri, eps: f64, allowReversed, onBoundary: bool) -> bool {
	t1, t2 := a1, a2
	if !checkTriWinding(&t1, allowReversed) || !checkTriWinding(&t2, allowReversed) {
		return false
	}

	// For each edge E of one triangle, if all points of the other lie on the external side of E the triangles do not collide.
	firsts := [2]Tri{t1, t2}
	seconds := [2]Tri{t2, t1}
	for p in 0 ..< 2 {
		a, b := firsts[p], seconds[p]
		for i in 0 ..< 3 {
			j := (i + 1) % 3
			all := true
			for k in 0 ..< 3 {
				e := Tri{a[2 * i], a[2 * i + 1], a[2 * j], a[2 * j + 1], b[2 * k], b[2 * k + 1]}
				if !chkEdge(e, eps, onBoundary) {
					all = false
				}
			}
			if all {
				return false
			}
		}
	}
	return true
}

str :: proc(b: bool) -> string {
	return "True" if b else "False"
}

show :: proc(got, expected: bool) {
	fmt.println(str(got), str(expected))
}

main :: proc() {
	show(triTri2D({0, 0, 5, 0, 0, 5}, {0, 0, 5, 0, 0, 6}, 0.0, false, true), true)
	show(triTri2D({0, 0, 0, 5, 5, 0}, {0, 0, 0, 6, 5, 0}, 0.0, true, true), true)
	show(triTri2D({0, 0, 5, 0, 0, 5}, {-10, 0, -5, 0, -1, 6}, 0.0, false, true), false)
	show(triTri2D({0, 0, 5, 0, 2.5, 5}, {0, 4, 2.5, -1, 5, 4}, 0.0, false, true), true)
	show(triTri2D({0, 0, 1, 1, 0, 2}, {2, 1, 3, 0, 3, 2}, 0.0, false, true), false)
	show(triTri2D({0, 0, 1, 1, 0, 2}, {2, 1, 3, -2, 3, 4}, 0.0, false, true), false)
	// Barely touching
	show(triTri2D({0, 0, 1, 0, 0, 1}, {1, 0, 2, 0, 1, 1}, 0.0, false, true), true)
	show(triTri2D({0, 0, 1, 0, 0, 1}, {1, 0, 2, 0, 1, 1}, 0.0, false, false), false)
}
