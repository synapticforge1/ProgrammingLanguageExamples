// Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py: one "Convex Hull: [...]" line with ", " between points; the RC "points:" and "verified:" prints are dropped, the assertions stay). See ATTRIBUTION.md.
// Andrew's monotone chain algorithm.
// Sort the points lexicographically, then build the lower and
// upper hulls, discarding non-left turns (collinear interior
// points are dropped). Runs in O(n log n).
struct Pt {
	x int
	y int
}

fn cross(o Pt, a Pt, b Pt) int {
	return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
}

fn convex_hull(input []Pt) []Pt {
	mut pts := input.clone()
	pts.sort_with_compare(fn (a &Pt, b &Pt) int {
		if a.x != b.x {
			return if a.x < b.x { -1 } else { 1 }
		}
		return if a.y < b.y { -1 } else if a.y > b.y { 1 } else { 0 }
	})
	// Deduplicate.
	mut uniq := []Pt{}
	for p in pts {
		if uniq.len == 0 || uniq.last() != p {
			uniq << p
		}
	}
	if uniq.len <= 1 {
		return uniq
	}
	mut lower := []Pt{}
	for p in uniq {
		for lower.len >= 2 && cross(lower[lower.len - 2], lower.last(), p) <= 0 {
			lower.pop()
		}
		lower << p
	}
	mut upper := []Pt{}
	for i := uniq.len - 1; i >= 0; i-- {
		p := uniq[i]
		for upper.len >= 2 && cross(upper[upper.len - 2], upper.last(), p) <= 0 {
			upper.pop()
		}
		upper << p
	}
	// Drop the last point of each chain (repeated endpoints).
	lower.pop()
	upper.pop()
	return array_concat(lower, upper)
}

fn array_concat(a []Pt, b []Pt) []Pt {
	mut r := a.clone()
	for p in b {
		r << p
	}
	return r
}

fn fmt_pts(pts []Pt) string {
	mut parts := []string{}
	for p in pts {
		parts << '(${p.x}, ${p.y})'
	}
	return parts.join(', ')
}

fn main() {
	pts := [Pt{16, 3}, Pt{12, 17}, Pt{0, 6}, Pt{-4, -6}, Pt{16, 6}, Pt{16, -7}, Pt{16, -3},
		Pt{17, -4}, Pt{5, 19}, Pt{19, -8}, Pt{3, 16}, Pt{12, 13}, Pt{3, -4}, Pt{17, 5},
		Pt{-3, 15}, Pt{-3, -9}, Pt{0, 11}, Pt{-9, -3}, Pt{-4, -2}, Pt{12, 10}]
	hull := convex_hull(pts)
	println('Convex Hull: [${fmt_pts(hull)}]')
	expected := [Pt{-9, -3}, Pt{-3, -9}, Pt{19, -8}, Pt{17, 5}, Pt{12, 17}, Pt{5, 19},
		Pt{-3, 15}]
	// Same set of points (order and starting point may differ).
	assert hull.len == expected.len
	for e in expected {
		assert e in hull
	}
	for p in hull {
		assert p in expected
	}
}
