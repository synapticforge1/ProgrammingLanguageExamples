// Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: prints "(5.0, 5.0)" (one decimal) and only the crossing case; the asserts are kept.
import math

// Line through (x1,y1)-(x2,y2) and (x3,y3)-(x4,y4). Returns ok=false when
// the lines are parallel or coincident.
fn intersect(x1 f64, y1 f64, x2 f64, y2 f64, x3 f64, y3 f64, x4 f64, y4 f64) (f64, f64, bool) {
	den := (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4)
	if math.abs(den) < 1e-12 {
		return 0, 0, false
	}
	t := ((x1 - x3) * (y3 - y4) - (y1 - y3) * (x3 - x4)) / den
	return x1 + t * (x2 - x1), y1 + t * (y2 - y1), true
}

fn main() {
	x, y, ok := intersect(4, 0, 6, 10, 0, 3, 10, 7)
	if ok {
		println('(${x:.1f}, ${y:.1f})')
		assert math.abs(x - 5) < 1e-9 && math.abs(y - 5) < 1e-9
	} else {
		println('the lines are parallel')
	}
	_, _, ok2 := intersect(0, 0, 1, 1, 0, 1, 1, 2)
	assert !ok2
}
