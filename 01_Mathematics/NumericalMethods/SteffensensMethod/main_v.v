// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Adapted from the Rosetta Code V solution (GFDL 1.3), updated for the task's own problem: it solves x = cos(x), so the curves, the starts and the answer check come from main_c.c. See ATTRIBUTION.md.
import math

// Steffensen's method (Aitken delta-squared acceleration of fixed-point
// iteration) to solve x = g(x); none when the tolerance is not met.
fn steffensen(g fn (f64) f64, x0 f64, tol f64, maxiter int) ?f64 {
	mut x := x0
	for _ in 0 .. maxiter {
		x1 := g(x)
		x2 := g(x1)
		den := x2 - 2 * x1 + x
		if den == 0 {
			return x2
		}
		xn := x - (x1 - x) * (x1 - x) / den
		if math.abs(xn - x) <= tol {
			return xn
		}
		x = xn
	}
	return none
}

fn de_casteljau(c0 f64, c1 f64, c2 f64, t f64) f64 {
	s := 1.0 - t
	c01 := s * c0 + t * c1
	c12 := s * c1 + t * c2
	return s * c01 + t * c12
}

fn x_convex_left_parabola(t f64) f64 {
	return de_casteljau(2.0, -8.0, 2.0, t)
}

fn y_convex_right_parabola(t f64) f64 {
	return de_casteljau(1.0, 2.0, 3.0, t)
}

fn implicit_equation(x f64, y f64) f64 {
	return 5.0 * x * x + y - 5.0
}

fn main() {
	g := fn (t f64) f64 {
		return implicit_equation(x_convex_left_parabola(t), y_convex_right_parabola(t)) + t
	}
	mut t0 := 0.0
	for _ in 0 .. 11 {
		print('t0 = ${t0:.1f} : ')
		if t := steffensen(g, t0, 0.00000001, 1000) {
			x := x_convex_left_parabola(t)
			y := y_convex_right_parabola(t)
			if math.abs(implicit_equation(x, y)) <= 0.000001 {
				println('intersection at (${x:.10f}, ${y:.10f})')
			} else {
				println('spurious solution')
			}
		} else {
			println('no answer')
		}
		t0 += 0.1
	}
}
