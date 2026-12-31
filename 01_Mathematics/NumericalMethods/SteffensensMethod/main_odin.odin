// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"

Fun :: proc(t: f64) -> f64

aitken :: proc(func: Fun, p0: f64) -> f64 {
	p1 := func(p0)
	p2 := func(p1)
	p1m0 := p1 - p0
	return p0 - p1m0 * p1m0 / (p2 - 2.0 * p1 + p0)
}

steffensen_aitken :: proc(func: Fun, pinit, tol: f64, maxiter: int) -> f64 {
	p0 := pinit
	p := aitken(func, p0)
	iter := 1
	for abs(p - p0) > tol && iter < maxiter {
		p0 = p
		p = aitken(func, p0)
		iter += 1
	}
	if abs(p - p0) > tol {
		return math.nan_f64()
	}
	return p
}

de_casteljau :: proc(c0, c1, c2, t: f64) -> f64 {
	s := 1.0 - t
	c01 := s * c0 + t * c1
	c12 := s * c1 + t * c2
	return s * c01 + t * c12
}

x_convex_left_parabola :: proc(t: f64) -> f64 {
	return de_casteljau(2.0, -8.0, 2.0, t)
}

y_convex_right_parabola :: proc(t: f64) -> f64 {
	return de_casteljau(1.0, 2.0, 3.0, t)
}

implicit_equation :: proc(x, y: f64) -> f64 {
	return 5.0 * x * x + y - 5.0
}

f :: proc(t: f64) -> f64 {
	x := x_convex_left_parabola(t)
	y := y_convex_right_parabola(t)
	return implicit_equation(x, y) + t
}

main :: proc() {
	t0 := 0.0
	for _ in 0 ..< 11 {
		fmt.printf("t0 = %.1f : ", t0)
		t := steffensen_aitken(f, t0, 0.00000001, 1000)
		if math.is_nan(t) {
			fmt.println("no answer")
		} else {
			x := x_convex_left_parabola(t)
			y := y_convex_right_parabola(t)
			if abs(implicit_equation(x, y)) <= 0.000001 {
				fmt.printf("intersection at (%.10f, %.10f)\n", x, y)
			} else {
				fmt.println("spurious solution")
			}
		}
		t0 += 0.1
	}
}
