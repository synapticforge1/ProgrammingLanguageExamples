// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; the cases and the order of the checks follow main_py, the diameter case gives two equal circles; each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

const two = 'two circles.'
const r0 = 'radius of zero'
const co = 'coincident points gives infinite number of Circles'
const far = 'separation of points > diameter'

struct Point {
	x f64
	y f64
}

// each value rounded to 14 significant digits (D74): the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up); ".0" on a whole number
fn fmt(x f64) string {
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.14g', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	if !s.contains('.') && !s.contains('e') {
		return s + '.0'
	}
	return s
}

fn fixed6(x f64) string {
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%f', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	return s
}

fn circles(p1 Point, p2 Point, r f64) (Point, Point, string) {
	mut case := ''
	c1, c2 := p1, p2
	if r == 0 {
		return c1, c2, r0
	}
	if p1 == p2 {
		case = co
		return c1, c2, case
	}
	dx := p2.x - p1.x
	dy := p2.y - p1.y
	q := math.hypot(dx, dy)
	if q > 2 * r {
		case = far
		return c1, c2, case
	}
	m := Point{(p1.x + p2.x) / 2, (p1.y + p2.y) / 2}
	if q == 2 * r {
		return m, m, two
	}
	d := math.sqrt(r * r - q * q / 4)
	ox := d * dx / q
	oy := d * dy / q
	return Point{m.x - oy, m.y + ox}, Point{m.x + oy, m.y - ox}, two
}

struct Cir {
	p1 Point
	p2 Point
	r  f64
}

const td = [
	Cir{Point{0.1234, 0.9876}, Point{0.8765, 0.2345}, 2.0},
	Cir{Point{0.0000, 2.0000}, Point{0.0000, 0.0000}, 1.0},
	Cir{Point{0.1234, 0.9876}, Point{0.1234, 0.9876}, 2.0},
	Cir{Point{0.1234, 0.9876}, Point{0.8765, 0.2345}, 0.5},
	Cir{Point{0.1234, 0.9876}, Point{0.1234, 0.9876}, 0.0},
]

fn main() {
	for tc in td {
		println('Through points:')
		println('  Pt(x=${fmt(tc.p1.x)}, y=${fmt(tc.p1.y)}),')
		println('  Pt(x=${fmt(tc.p2.x)}, y=${fmt(tc.p2.y)})')
		println('  and radius ${fixed6(tc.r)}')
		println('You can construct the following circles:')
		c1, c2, case := circles(tc.p1, tc.p2, tc.r)
		if case == two {
			println('  Circle(x=${fmt(c1.x)}, y=${fmt(c1.y)}, r=${fmt(math.abs(tc.r))})')
			println('  Circle(x=${fmt(c2.x)}, y=${fmt(c2.y)}, r=${fmt(math.abs(tc.r))})')
		} else {
			println('  ERROR: ${case}')
		}
		println('')
	}
}
