// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (the Rosetta Code V solution is a divide-and-conquer search over sample points, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
import math

struct XY {
mut:
	x   f64
	y   f64
	key i64
}

fn distance(p1 XY, p2 XY) f64 {
	dx := p2.x - p1.x
	dy := p2.y - p1.y
	return math.sqrt(dx * dx + dy * dy)
}

fn closest_pair(input []XY) ?[]XY {
	if input.len < 2 {
		return none
	}
	mut s := input.clone()
	scale := 100.0
	mut dxi := 0.0
	mut j := 1
	for {
		rp := j % s.len
		xi := s[rp]
		dxi = 2 * scale
		for p in 0 .. s.len {
			if p != rp {
				dq := distance(xi, s[p])
				if dq < dxi {
					dxi = dq
				}
			}
		}
		inv_b := 3 / dxi
		mx := i64(scale * inv_b) + 1
		mut hm := map[i64]int{}
		for ip in 0 .. s.len {
			key := i64(s[ip].x * inv_b) * mx + i64(s[ip].y * inv_b)
			s[ip].key = key
			hm[key] = hm[key] + 1
		}
		mut s2 := []XY{}
		nx := [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1]
		for p in s {
			mut nn := 0
			for ofs in nx {
				nn += hm[p.key + ofs]
				if nn > 1 {
					s2 << p
					break
				}
			}
		}
		if s2.len == 0 {
			break
		}
		s = s2.clone()
		j++
	}
	inv_b2 := 1 / dxi
	mx2 := i64(scale * inv_b2) + 1
	mut hm2 := map[i64][]int{}
	for i in 0 .. s.len {
		key := i64(s[i].x * inv_b2) * mx2 + i64(s[i].y * inv_b2)
		s[i].key = key
		mut cell := hm2[key]
		cell << i
		hm2[key] = cell
	}
	mut min := scale * 2
	mut best := []XY{}
	nx2 := [-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1]
	for ip in 0 .. s.len {
		p := s[ip]
		for ofs in nx2 {
			if (p.key + ofs) in hm2 {
				for iq in hm2[p.key + ofs] {
					if ip != iq {
						d1 := distance(p, s[iq])
						if d1 < min {
							min = d1
							best = [p, s[iq]]
						}
					}
				}
			}
		}
	}
	if best.len == 0 {
		return none
	}
	return best
}

struct Rng {
mut:
	state i64 = 1
}

fn (mut r Rng) coord() f64 {
	r.state = r.state * 48271 % 2147483647
	return f64(r.state % 100000000) / 1e6
}

fn main() {
	n := 20000
	mut rng := Rng{}
	mut points := []XY{}
	for _ in 0 .. n {
		x := rng.coord()
		y := rng.coord()
		points << XY{x, y, 0}
	}
	if r := closest_pair(points) {
		println('Point 1: {X: ${r[0].x:.6f}, Y: ${r[0].y:.6f}}')
		println('Point 2: {X: ${r[1].x:.6f}, Y: ${r[1].y:.6f}}')
		println('Distance: ${distance(r[0], r[1]):.10f}')
	}
}
