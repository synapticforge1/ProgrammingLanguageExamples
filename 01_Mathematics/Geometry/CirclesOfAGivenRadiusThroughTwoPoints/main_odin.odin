// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

// each value rounded to 14 significant digits (D74): scientific text with 13 digits after the point, read back;
// %v prints the shortest form, and a whole number gets ".0"
fmt14 :: proc(x: f64) -> string {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	s := fmt.tprintf("%v", v)
	if !strings.contains(s, ".") && !strings.contains(s, "e") {
		return fmt.tprintf("%s.0", s)
	}
	return s
}

Pt :: struct {
	x, y: f64,
}

Circle :: struct {
	x, y, r: f64,
}

// returns the error text, or "" when both circles were computed
circles_from_p1p2r :: proc(p1, p2: Pt, r: f64) -> (c1, c2: Circle, err: string) {
	if r == 0.0 {
		err = "radius of zero"
		return
	}
	if p1.x == p2.x && p1.y == p2.y {
		err = "coincident points gives infinite number of Circles"
		return
	}
	// delta x, delta y between points
	dx := p2.x - p1.x
	dy := p2.y - p1.y
	// dist between points
	q := math.sqrt(dx * dx + dy * dy)
	if q > 2.0 * r {
		err = "separation of points > diameter"
		return
	}
	// halfway point
	x3 := (p1.x + p2.x) / 2
	y3 := (p1.y + p2.y) / 2
	// distance along the mirror line
	d := math.sqrt(r * r - (q / 2) * (q / 2))
	c1 = Circle{x3 - d * dy / q, y3 + d * dx / q, abs(r)}
	c2 = Circle{x3 + d * dy / q, y3 - d * dx / q, abs(r)}
	return
}

main :: proc() {
	p1s := [5]Pt{{0.1234, 0.9876}, {0.0, 2.0}, {0.1234, 0.9876}, {0.1234, 0.9876}, {0.1234, 0.9876}}
	p2s := [5]Pt{{0.8765, 0.2345}, {0.0, 0.0}, {0.1234, 0.9876}, {0.8765, 0.2345}, {0.1234, 0.9876}}
	rs := [5]f64{2.0, 1.0, 2.0, 0.5, 0.0}
	for i in 0 ..< 5 {
		fmt.printf("Through points:\n  Pt(x=%s, y=%s),\n  Pt(x=%s, y=%s)\n  and radius %.6f\nYou can construct the following circles:\n",
			fmt14(p1s[i].x), fmt14(p1s[i].y), fmt14(p2s[i].x), fmt14(p2s[i].y), rs[i])
		c1, c2, err := circles_from_p1p2r(p1s[i], p2s[i], rs[i])
		if len(err) > 0 {
			fmt.printf("  ERROR: %s\n\n", err)
		} else {
			fmt.printf("  Circle(x=%s, y=%s, r=%s)\n", fmt14(c1.x), fmt14(c1.y), fmt14(c1.r))
			fmt.printf("  Circle(x=%s, y=%s, r=%s)\n\n", fmt14(c2.x), fmt14(c2.y), fmt14(c2.r))
		}
	}
}
