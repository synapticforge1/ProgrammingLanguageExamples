// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output: it prints the vertices (each value rounded to 14 significant digits, D74) and writes plot.svg (D16). See ATTRIBUTION.md.
// Changed from the solution: a point on the clip edge is outside (strict test as main_py.py; the solution counts it as inside and lists 12 points), and the clip edges run from the previous vertex to the next as in main_py.py.
import os
import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

struct Pt {
	x f64
	y f64
}

// Sutherland-Hodgman: clip subject polygon against each clip edge in turn.
fn inside_edge(p Pt, a Pt, b Pt) bool {
	return (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x) > 0
}

fn intersect(p1 Pt, p2 Pt, a Pt, b Pt) Pt {
	d1x, d1y := p2.x - p1.x, p2.y - p1.y
	d2x, d2y := b.x - a.x, b.y - a.y
	t := ((a.x - p1.x) * d2y - (a.y - p1.y) * d2x) / (d1x * d2y - d1y * d2x)
	return Pt{p1.x + t * d1x, p1.y + t * d1y}
}

fn clip(subject []Pt, clip_poly []Pt) []Pt {
	mut out := subject.clone()
	for i in 0 .. clip_poly.len {
		a := clip_poly[(i + clip_poly.len - 1) % clip_poly.len]
		b := clip_poly[i]
		input := out.clone()
		out = []Pt{}
		if input.len == 0 {
			break
		}
		mut s := input[input.len - 1]
		for e in input {
			if inside_edge(e, a, b) {
				if !inside_edge(s, a, b) {
					out << intersect(s, e, a, b)
				}
				out << e
			} else if inside_edge(s, a, b) {
				out << intersect(s, e, a, b)
			}
			s = e
		}
	}
	return out
}

// 14 significant digits (D74): the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up); ".0" on a whole number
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

// hundredths as an integer, so every language writes the same text: 116.67
fn svg_path(pts []Pt) string {
	mut parts := []string{}
	for i, p in pts {
		x := i64(math.floor(p.x * 100 + 0.5))
		y := i64(math.floor(p.y * 100 + 0.5))
		c := if i == 0 { 'M' } else { 'L' }
		parts << '${c} ${x / 100}.${x % 100:02} ${y / 100}.${y % 100:02}'
	}
	return parts.join(' ') + ' Z'
}

fn main() {
	subject := [Pt{50, 150}, Pt{200, 50}, Pt{350, 150}, Pt{350, 300},
		Pt{250, 300}, Pt{200, 250}, Pt{150, 350}, Pt{100, 250}, Pt{100, 200}]
	rect := [Pt{100, 100}, Pt{300, 100}, Pt{300, 300}, Pt{100, 300}]
	out := clip(subject, rect)
	println('Clipped polygon:')
	for p in out {
		println('(${fmt(p.x)}, ${fmt(p.y)})')
	}
	svg := '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400" viewBox="0 0 400 400">\n' +
		'<rect width="400" height="400" fill="white"/>\n' +
		'<path d="${svg_path(subject)}" fill="none" stroke="blue" stroke-width="2"/>\n' +
		'<path d="${svg_path(rect)}" fill="none" stroke="red" stroke-width="2"/>\n' +
		'<path d="${svg_path(out)}" fill="green" fill-opacity="0.4" stroke="green" stroke-width="1"/>\n' +
		'</svg>\n'
	os.write_file('plot.svg', svg) or { panic(err) }
	println('Wrote plot.svg')
}
