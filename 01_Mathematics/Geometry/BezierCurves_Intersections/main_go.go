// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_c.c (the Rosetta Code Go solution subdivides bounding boxes down to 1e-7 and finds slightly different digits, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
package main

import (
	"fmt"
	"math"
)

type spline struct{ c0, c1, c2 float64 }
type curve struct{ x, y spline }

func bernsteinToSpower(b0, b1, b2 float64) spline {
	return spline{b0, (2 * b1) - b0 - b2, b2}
}

func splinePortion(s spline, t0, t1 float64) spline {
	t0t0 := t0 * t0
	t0t1 := t0 * t1
	t1t1 := t1 * t1
	c2p1m0 := s.c2 + s.c1 - s.c0
	var t spline
	t.c0 = s.c0 + (c2p1m0 * t0) - (s.c1 * t0t0)
	t.c1 = (s.c1 * t1t1) - (2 * s.c1 * t0t1) + (s.c1 * t0t0)
	t.c2 = s.c0 + (c2p1m0 * t1) - (s.c1 * t1t1)
	return t
}

func curvePortion(c curve, t0, t1 float64) curve {
	return curve{splinePortion(c.x, t0, t1), splinePortion(c.y, t0, t1)}
}

func flatEnough(c curve, tol float64) bool {
	dx := c.x.c2 - c.x.c0
	dy := c.y.c2 - c.y.c0
	errorSquared := 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1))
	lengthSquared := (dx * dx) + (dy * dy)
	return errorSquared <= lengthSquared*tol*tol
}

func testLineSegmentIntersection(ax0, ax1, ay0, ay1, bx0, bx1, by0, by1 float64) (bool, float64, float64) {
	anumer := (bx1-bx0)*ay0 - (by1-by0)*ax0 + bx0*by1 - bx1*by0
	bnumer := -((ax1-ax0)*by0 - (ay1-ay0)*bx0 + ax0*ay1 - ax1*ay0)
	denom := (ax1-ax0)*(by1-by0) - (ay1-ay0)*(bx1-bx0)
	ta := anumer / denom
	tb := bnumer / denom
	if 0 <= ta && ta <= 1 && 0 <= tb && tb <= 1 {
		x := ((1 - ta) * ax0) + (ta * ax1)
		y := ((1 - ta) * ay0) + (ta * ay1)
		return true, x, y
	}
	return false, 0, 0
}

func tooClose(x, y float64, xs, ys []float64, spacing float64) bool {
	for i := range xs {
		if math.Abs(x-xs[i]) < spacing && math.Abs(y-ys[i]) < spacing {
			return true
		}
	}
	return false
}

func recursion(tp0, tp1, tq0, tq1 float64, P, Q curve, tol, spacing float64, maxPoints int, xs, ys *[]float64) {
	if len(*xs) == maxPoints {
		return
	}
	if !flatEnough(curvePortion(P, tp0, tp1), tol) {
		tpHalf := (0.5 * tp0) + (0.5 * tp1)
		if !flatEnough(curvePortion(Q, tq0, tq1), tol) {
			tqHalf := (0.5 * tq0) + (0.5 * tq1)
			recursion(tp0, tpHalf, tq0, tqHalf, P, Q, tol, spacing, maxPoints, xs, ys)
			recursion(tp0, tpHalf, tqHalf, tq1, P, Q, tol, spacing, maxPoints, xs, ys)
			recursion(tpHalf, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, xs, ys)
			recursion(tpHalf, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, xs, ys)
		} else {
			recursion(tp0, tpHalf, tq0, tq1, P, Q, tol, spacing, maxPoints, xs, ys)
			recursion(tpHalf, tp1, tq0, tq1, P, Q, tol, spacing, maxPoints, xs, ys)
		}
	} else if !flatEnough(curvePortion(Q, tq0, tq1), tol) {
		tqHalf := (0.5 * tq0) + (0.5 * tq1)
		recursion(tp0, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, xs, ys)
		recursion(tp0, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, xs, ys)
	} else {
		P1 := curvePortion(P, tp0, tp1)
		Q1 := curvePortion(Q, tq0, tq1)
		ok, x, y := testLineSegmentIntersection(P1.x.c0, P1.x.c2, P1.y.c0, P1.y.c2,
			Q1.x.c0, Q1.x.c2, Q1.y.c0, Q1.y.c2)
		if ok && !tooClose(x, y, *xs, *ys, spacing) {
			*xs = append(*xs, x)
			*ys = append(*ys, y)
		}
	}
}

func main() {
	P := curve{bernsteinToSpower(-1, 0, 1), bernsteinToSpower(0, 10, 0)}
	Q := curve{bernsteinToSpower(2, -8, 2), bernsteinToSpower(1, 2, 3)}
	flatnessTolerance := 0.001
	pointSpacing := 0.000001 // max norm minimum spacing
	maxPoints := 10
	var xs, ys []float64
	recursion(0, 1, 0, 1, P, Q, flatnessTolerance, pointSpacing, maxPoints, &xs, &ys)
	for i := range xs {
		fmt.Printf("(%.6f, %.6f)\n", xs[i], ys[i])
	}
}
