// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
package main

import "core:fmt"

Spline :: struct {
	c0, c1, c2: f64,
}

Curve :: struct {
	x, y: Spline,
}

Hit :: struct {
	x, y: f64,
}

bernstein_to_spower :: proc(b0, b1, b2: f64) -> Spline {
	return Spline{b0, (2 * b1) - b0 - b2, b2}
}

spline_portion :: proc(s: Spline, t0, t1: f64) -> Spline {
	t0_t0 := t0 * t0
	t0_t1 := t0 * t1
	t1_t1 := t1 * t1
	c2p1m0 := s.c2 + s.c1 - s.c0
	return Spline{
		s.c0 + (c2p1m0 * t0) - (s.c1 * t0_t0),
		(s.c1 * t1_t1) - (2 * s.c1 * t0_t1) + (s.c1 * t0_t0),
		s.c0 + (c2p1m0 * t1) - (s.c1 * t1_t1),
	}
}

curve_portion :: proc(c: Curve, t0, t1: f64) -> Curve {
	return Curve{spline_portion(c.x, t0, t1), spline_portion(c.y, t0, t1)}
}

flat_enough :: proc(c: Curve, tol: f64) -> bool {
	dx := c.x.c2 - c.x.c0
	dy := c.y.c2 - c.y.c0
	error_squared := 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1))
	length_squared := (dx * dx) + (dy * dy)
	return error_squared <= length_squared * tol * tol
}

test_line_segment_intersection :: proc(ax0, ax1, ay0, ay1, bx0, bx1, by0, by1: f64) -> (ok: bool, x, y: f64) {
	anumer := ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0)
	bnumer := -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0)
	denom := ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0))
	ta := anumer / denom
	tb := bnumer / denom
	if 0 <= ta && ta <= 1 && 0 <= tb && tb <= 1 {
		return true, ((1 - ta) * ax0) + (ta * ax1), ((1 - ta) * ay0) + (ta * ay1)
	}
	return false, 0, 0
}

too_close :: proc(x, y: f64, pts: []Hit, spacing: f64) -> bool {
	for p in pts {
		if abs(x - p.x) < spacing && abs(y - p.y) < spacing {
			return true
		}
	}
	return false
}

recursion :: proc(tp0, tp1, tq0, tq1: f64, P, Q: Curve, tol, spacing: f64, max_points: int, pts: ^[dynamic]Hit) {
	if len(pts^) == max_points {
		return
	} else if !flat_enough(curve_portion(P, tp0, tp1), tol) {
		tp_half := (0.5 * tp0) + (0.5 * tp1)
		if !flat_enough(curve_portion(Q, tq0, tq1), tol) {
			tq_half := (0.5 * tq0) + (0.5 * tq1)
			recursion(tp0, tp_half, tq0, tq_half, P, Q, tol, spacing, max_points, pts)
			recursion(tp0, tp_half, tq_half, tq1, P, Q, tol, spacing, max_points, pts)
			recursion(tp_half, tp1, tq0, tq_half, P, Q, tol, spacing, max_points, pts)
			recursion(tp_half, tp1, tq_half, tq1, P, Q, tol, spacing, max_points, pts)
		} else {
			recursion(tp0, tp_half, tq0, tq1, P, Q, tol, spacing, max_points, pts)
			recursion(tp_half, tp1, tq0, tq1, P, Q, tol, spacing, max_points, pts)
		}
	} else if !flat_enough(curve_portion(Q, tq0, tq1), tol) {
		tq_half := (0.5 * tq0) + (0.5 * tq1)
		recursion(tp0, tp1, tq0, tq_half, P, Q, tol, spacing, max_points, pts)
		recursion(tp0, tp1, tq_half, tq1, P, Q, tol, spacing, max_points, pts)
	} else {
		p1 := curve_portion(P, tp0, tp1)
		q1 := curve_portion(Q, tq0, tq1)
		ok, x, y := test_line_segment_intersection(p1.x.c0, p1.x.c2, p1.y.c0, p1.y.c2, q1.x.c0, q1.x.c2, q1.y.c0, q1.y.c2)
		if ok && !too_close(x, y, pts[:], spacing) {
			append(pts, Hit{x, y})
		}
	}
}

main :: proc() {
	P := Curve{bernstein_to_spower(-1, 0, 1), bernstein_to_spower(0, 10, 0)}
	Q := Curve{bernstein_to_spower(2, -8, 2), bernstein_to_spower(1, 2, 3)}
	flatness_tolerance := 0.001
	point_spacing := 0.000001 // max norm minimum spacing
	max_points := 10
	pts: [dynamic]Hit
	recursion(0, 1, 0, 1, P, Q, flatness_tolerance, point_spacing, max_points, &pts)
	for p in pts {
		fmt.printf("(%.6f, %.6f)\n", p.x, p.y)
	}
}
