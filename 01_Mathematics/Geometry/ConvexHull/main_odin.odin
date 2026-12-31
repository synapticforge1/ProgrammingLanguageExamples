// Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Point :: struct {
	x, y: int,
}

// true if the three points make a counter-clockwise turn
ccw :: proc(a, b, c: Point) -> bool {
	return ((b.x - a.x) * (c.y - a.y)) > ((b.y - a.y) * (c.x - a.x))
}

convex_hull :: proc(p: []Point) -> [dynamic]Point {
	h: [dynamic]Point
	if len(p) == 0 {
		return h
	}
	// stable insertion sort by x only, as main_py.py's list.sort does
	for i in 1 ..< len(p) {
		key := p[i]
		j := i - 1
		for j >= 0 && p[j].x > key.x {
			p[j + 1] = p[j]
			j -= 1
		}
		p[j + 1] = key
	}

	// lower hull
	for pt in p {
		for len(h) >= 2 && !ccw(h[len(h) - 2], h[len(h) - 1], pt) {
			pop(&h)
		}
		append(&h, pt)
	}

	// upper hull
	t := len(h) + 1
	for i := len(p) - 2; i >= 0; i -= 1 {
		pt := p[i]
		for len(h) >= t && !ccw(h[len(h) - 2], h[len(h) - 1], pt) {
			pop(&h)
		}
		append(&h, pt)
	}

	pop(&h)
	return h
}

main :: proc() {
	points := [?]Point{
		{16, 3}, {12, 17}, {0, 6}, {-4, -6}, {16, 6},
		{16, -7}, {16, -3}, {17, -4}, {5, 19}, {19, -8},
		{3, 16}, {12, 13}, {3, -4}, {17, 5}, {-3, 15},
		{-3, -9}, {0, 11}, {-9, -3}, {-4, -2}, {12, 10},
	}
	hull := convex_hull(points[:])
	defer delete(hull)
	fmt.print("Convex Hull: [")
	for pt, i in hull {
		if i > 0 {
			fmt.print(", ")
		}
		fmt.printf("(%d, %d)", pt.x, pt.y)
	}
	fmt.println("]")
}
