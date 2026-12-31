// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_c.c (the Rosetta Code V solution subdivides curves down to 1e-7 and finds slightly different digits, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
import math

struct Spline {
	c0 f64
	c1 f64
	c2 f64
}

struct Curve {
	x Spline
	y Spline
}

struct Hit {
	ok bool
	x  f64
	y  f64
}

fn bernstein_to_spower(b0 f64, b1 f64, b2 f64) Spline {
	return Spline{b0, (2 * b1) - b0 - b2, b2}
}

fn spline_portion(s Spline, t0 f64, t1 f64) Spline {
	t0_t0 := t0 * t0
	t0_t1 := t0 * t1
	t1_t1 := t1 * t1
	c2p1m0 := s.c2 + s.c1 - s.c0
	return Spline{
		c0: s.c0 + (c2p1m0 * t0) - (s.c1 * t0_t0)
		c1: (s.c1 * t1_t1) - (2 * s.c1 * t0_t1) + (s.c1 * t0_t0)
		c2: s.c0 + (c2p1m0 * t1) - (s.c1 * t1_t1)
	}
}

fn curve_portion(c Curve, t0 f64, t1 f64) Curve {
	return Curve{spline_portion(c.x, t0, t1), spline_portion(c.y, t0, t1)}
}

fn flat_enough(c Curve, tol f64) bool {
	dx := c.x.c2 - c.x.c0
	dy := c.y.c2 - c.y.c0
	error_squared := 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1))
	length_squared := (dx * dx) + (dy * dy)
	return error_squared <= length_squared * tol * tol
}

fn test_line_segment_intersection(ax0 f64, ax1 f64, ay0 f64, ay1 f64, bx0 f64, bx1 f64, by0 f64, by1 f64) Hit {
	anumer := ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0)
	bnumer := -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0)
	denom := ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0))
	ta := anumer / denom
	tb := bnumer / denom
	if 0 <= ta && ta <= 1 && 0 <= tb && tb <= 1 {
		return Hit{true, ((1 - ta) * ax0) + (ta * ax1), ((1 - ta) * ay0) + (ta * ay1)}
	}
	return Hit{}
}

fn too_close(x f64, y f64, pts []Hit, spacing f64) bool {
	for p in pts {
		if math.abs(x - p.x) < spacing && math.abs(y - p.y) < spacing {
			return true
		}
	}
	return false
}

fn recursion(tp0 f64, tp1 f64, tq0 f64, tq1 f64, p Curve, q Curve, tol f64, spacing f64, max_points int, mut pts []Hit) {
	if pts.len == max_points {
		return
	} else if !flat_enough(curve_portion(p, tp0, tp1), tol) {
		tp_half := (0.5 * tp0) + (0.5 * tp1)
		if !flat_enough(curve_portion(q, tq0, tq1), tol) {
			tq_half := (0.5 * tq0) + (0.5 * tq1)
			recursion(tp0, tp_half, tq0, tq_half, p, q, tol, spacing, max_points, mut pts)
			recursion(tp0, tp_half, tq_half, tq1, p, q, tol, spacing, max_points, mut pts)
			recursion(tp_half, tp1, tq0, tq_half, p, q, tol, spacing, max_points, mut pts)
			recursion(tp_half, tp1, tq_half, tq1, p, q, tol, spacing, max_points, mut pts)
		} else {
			recursion(tp0, tp_half, tq0, tq1, p, q, tol, spacing, max_points, mut pts)
			recursion(tp_half, tp1, tq0, tq1, p, q, tol, spacing, max_points, mut pts)
		}
	} else if !flat_enough(curve_portion(q, tq0, tq1), tol) {
		tq_half := (0.5 * tq0) + (0.5 * tq1)
		recursion(tp0, tp1, tq0, tq_half, p, q, tol, spacing, max_points, mut pts)
		recursion(tp0, tp1, tq_half, tq1, p, q, tol, spacing, max_points, mut pts)
	} else {
		p1 := curve_portion(p, tp0, tp1)
		q1 := curve_portion(q, tq0, tq1)
		h := test_line_segment_intersection(p1.x.c0, p1.x.c2, p1.y.c0, p1.y.c2, q1.x.c0, q1.x.c2,
			q1.y.c0, q1.y.c2)
		if h.ok && !too_close(h.x, h.y, pts, spacing) {
			pts << h
		}
	}
}

fn main() {
	p := Curve{bernstein_to_spower(-1, 0, 1), bernstein_to_spower(0, 10, 0)}
	q := Curve{bernstein_to_spower(2, -8, 2), bernstein_to_spower(1, 2, 3)}
	flatness_tolerance := 0.001
	point_spacing := 0.000001 // max norm minimum spacing
	max_points := 10
	mut pts := []Hit{}
	recursion(0, 1, 0, 1, p, q, flatness_tolerance, point_spacing, max_points, mut pts)
	for h in pts {
		println('(${h.x:.6f}, ${h.y:.6f})')
	}
}
