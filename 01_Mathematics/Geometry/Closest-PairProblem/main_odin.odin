// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
package main

import "core:fmt"
import "core:math"

XY :: struct {
	x, y: f64,
	key:  i64,
}

distance :: proc(p1, p2: XY) -> f64 {
	dx := p2.x - p1.x
	dy := p2.y - p1.y
	return math.sqrt(dx * dx + dy * dy)
}

closest_pair :: proc(input: []XY) -> (r1, r2: XY, found: bool) {
	if len(input) < 2 {
		panic("2 points required")
	}
	s := make([dynamic]XY)
	append(&s, ..input)
	scale :: 100.0
	dxi := 0.0
	for j := 1; ; j += 1 {
		rp := j % len(s)
		xi := s[rp]
		dxi = 2 * scale
		for p in 0 ..< len(s) {
			if p != rp {
				dq := distance(xi, s[p])
				if dq < dxi {
					dxi = dq
				}
			}
		}
		inv_b := 3 / dxi
		mx := i64(scale * inv_b) + 1
		hm := make(map[i64]int)
		for &p in s {
			key := i64(p.x * inv_b) * mx + i64(p.y * inv_b)
			p.key = key
			hm[key] = (hm[key] or_else 0) + 1
		}
		s2 := make([dynamic]XY)
		nx := [9]i64{-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1}
		for p in s {
			nn := 0
			for ofs in nx {
				nn += hm[p.key + ofs] or_else 0
				if nn > 1 {
					append(&s2, p)
					break
				}
			}
		}
		delete(hm)
		if len(s2) == 0 {
			delete(s2)
			break
		}
		delete(s)
		s = s2
	}
	inv_b2 := 1 / dxi
	mx2 := i64(scale * inv_b2) + 1
	hm2 := make(map[i64][dynamic]int)
	for i in 0 ..< len(s) {
		key := i64(s[i].x * inv_b2) * mx2 + i64(s[i].y * inv_b2)
		s[i].key = key
		cell := hm2[key] or_else nil
		append(&cell, i)
		hm2[key] = cell
	}
	min := scale * 2.0
	nx2 := [9]i64{-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1}
	for ip in 0 ..< len(s) {
		p := s[ip]
		for ofs in nx2 {
			cell, ok := hm2[p.key + ofs]
			if !ok {
				continue
			}
			for iq in cell {
				if ip != iq {
					d1 := distance(p, s[iq])
					if d1 < min {
						min = d1
						r1, r2 = p, s[iq]
						found = true
					}
				}
			}
		}
	}
	return
}

state: i64 = 1

coord :: proc() -> f64 {
	state = state * 48271 % 2147483647
	return f64(state % 100000000) / 1e6
}

main :: proc() {
	n :: 20000
	points := make([dynamic]XY)
	for _ in 0 ..< n {
		x := coord()
		y := coord()
		append(&points, XY{x, y, 0})
	}
	p1, p2, found := closest_pair(points[:])
	if found {
		fmt.printf("Point 1: {{X: %.6f, Y: %.6f}}\n", p1.x, p1.y)
		fmt.printf("Point 2: {{X: %.6f, Y: %.6f}}\n", p2.x, p2.y)
		fmt.printf("Distance: %.10f\n", distance(p1, p2))
	}
}
