// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output text. See ATTRIBUTION.md.
import math

struct Vec {
	x f64
	y f64
	z f64
}

// V prints a f64 in the shortest form with ".0" on a whole number, like Python's repr; -0.0 is shown as 0.0
fn fmt(v f64) string {
	if v == 0 {
		return '0.0'
	}
	return v.str()
}

fn (v Vec) str() string {
	return '[${fmt(v.x)}, ${fmt(v.y)}, ${fmt(v.z)}]'
}

// Ray origin o, direction d; plane normal n through point p.
// Returns the intersection point and ok=false when parallel.
fn intersect(o Vec, d Vec, n Vec, p Vec) (Vec, bool) {
	den := n.x * d.x + n.y * d.y + n.z * d.z
	if math.abs(den) < 1e-12 {
		return Vec{}, false
	}
	t := (n.x * (p.x - o.x) + n.y * (p.y - o.y) + n.z * (p.z - o.z)) / den
	return Vec{o.x + t * d.x, o.y + t * d.y, o.z + t * d.z}, true
}

fn main() {
	pt, ok := intersect(Vec{0, 0, 10}, Vec{0, -1, -1}, Vec{0, 0, 1}, Vec{0, 0, 5})
	if ok {
		// the page's check that the point lies on plane z=5 and on the ray stays, silently (its second output line is dropped)
		assert math.abs(pt.x) < 1e-9 && math.abs(pt.y + 5) < 1e-9 && math.abs(pt.z - 5) < 1e-9
		println('intersection at ${pt}')
	} else {
		println('ray is parallel to the plane')
	}
}
