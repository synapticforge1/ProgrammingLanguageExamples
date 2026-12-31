// Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

line_intersect :: proc(ax1, ay1, ax2, ay2, bx1, by1, bx2, by2: f64) -> (x: f64, y: f64, ok: bool) {
	d := (by2 - by1) * (ax2 - ax1) - (bx2 - bx1) * (ay2 - ay1)
	if d == 0 {return 0, 0, false}
	ua := ((bx2 - bx1) * (ay1 - by1) - (by2 - by1) * (ax1 - bx1)) / d
	ub := ((ax2 - ax1) * (ay1 - by1) - (ay2 - ay1) * (ax1 - bx1)) / d
	if !(0 <= ua && ua <= 1 && 0 <= ub && ub <= 1) {return 0, 0, false}
	return ax1 + ua * (ax2 - ax1), ay1 + ua * (ay2 - ay1), true
}

main :: proc() {
	// one decimal (the result is exactly 5.0)
	if x, y, ok := line_intersect(4, 0, 6, 10, 0, 3, 10, 7); ok {
		fmt.printf("(%.1f, %.1f)\n", x, y)
	} else {
		fmt.println("None")
	}
}
