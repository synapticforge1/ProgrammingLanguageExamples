// Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Output: main_py.py's "LineString [[x, y], ...]" form.
import math

struct Pt {
	x f64
	y f64
}

fn perp_dist(p Pt, a Pt, b Pt) f64 {
	dx, dy := b.x - a.x, b.y - a.y
	l := math.sqrt(dx * dx + dy * dy)
	if l == 0 {
		return math.sqrt((p.x - a.x) * (p.x - a.x) + (p.y - a.y) * (p.y - a.y))
	}
	return math.abs(dy * p.x - dx * p.y + b.x * a.y - b.y * a.x) / l
}

fn rdp(pts []Pt, eps f64) []Pt {
	if pts.len < 3 {
		return pts.clone()
	}
	mut dmax, mut idx := 0.0, 0
	for i in 1 .. pts.len - 1 {
		d := perp_dist(pts[i], pts[0], pts[pts.len - 1])
		if d > dmax {
			dmax, idx = d, i
		}
	}
	if dmax <= eps {
		return [pts[0], pts[pts.len - 1]]
	}
	mut left := rdp(pts[..idx + 1], eps)
	right := rdp(pts[idx..], eps)
	left << right[1..]
	return left
}

// whole numbers print without ".0", like main_py.py
fn num(x f64) string {
	if x == math.floor(x) {
		return int(x).str()
	}
	return x.str()
}

fn print_line(pts []Pt) {
	mut parts := []string{}
	for p in pts {
		parts << "[${num(p.x)}, ${num(p.y)}]"
	}
	println("LineString [${parts.join(", ")}]")
}

fn main() {
	pts := [Pt{0, 0}, Pt{1, 0.1}, Pt{2, -0.1}, Pt{3, 5}, Pt{4, 6}, Pt{5, 7},
		Pt{6, 8.1}, Pt{7, 9}, Pt{8, 9}, Pt{9, 9}]
	out := rdp(pts, 1.0)
	print_line(out)
	assert out.len == 5
}
