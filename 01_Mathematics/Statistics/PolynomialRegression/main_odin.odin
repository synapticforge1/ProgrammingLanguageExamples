// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Transliterated from main_v.v (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"

// solve returns x with a * x = b (a square, non-singular), using
// Gaussian elimination with partial pivoting.
solve :: proc(a: [$N][N]f64, b: [N]f64) -> [N]f64 {
	m := a
	x := b
	for col in 0 ..< N {
		piv := col
		for r in col + 1 ..< N {
			if abs(m[r][col]) > abs(m[piv][col]) {
				piv = r
			}
		}
		if piv != col {
			m[col], m[piv] = m[piv], m[col]
			x[col], x[piv] = x[piv], x[col]
		}
		for r in col + 1 ..< N {
			factor := m[r][col] / m[col][col]
			for c in col ..< N {
				m[r][c] -= factor * m[col][c]
			}
			x[r] -= factor * x[col]
		}
	}
	out: [N]f64
	for i := N - 1; i >= 0; i -= 1 {
		s := x[i]
		for c in i + 1 ..< N {
			s -= m[i][c] * out[c]
		}
		out[i] = s / m[i][i]
	}
	return out
}

// polyfit returns the coefficients (highest degree first) of the
// degree-DEGREE polynomial minimising the squared error on (xs, ys).
polyfit :: proc(xs, ys: [$L]f64, $DEGREE: int) -> [DEGREE + 1]f64 {
	M :: DEGREE + 1
	// Powers of x, computed once: xp[k][i] = xs[i]^k.
	xp: [2 * DEGREE + 1][L]f64
	xp[0] = 1.0
	for k in 1 ..< len(xp) {
		for v, i in xs {
			xp[k][i] = xp[k - 1][i] * v
		}
	}
	// Normal equations: a[p][q] = sum_i x_i^(p+q), b[p] = sum_i y_i x_i^p.
	a: [M][M]f64
	b: [M]f64
	for p in 0 ..< M {
		for q in 0 ..< M {
			for v in xp[p + q] {
				a[p][q] += v
			}
		}
		for y, i in ys {
			b[p] += y * xp[p][i]
		}
	}
	coeffs := solve(a, b) // ascending powers: b[0] + b[1] x + ...
	slice.reverse(coeffs[:])
	return coeffs
}

main :: proc() {
	xs := [11]f64{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
	ys := [11]f64{1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321}
	c := polyfit(xs, ys, 2)
	fmt.printf("Coefficients (High to Low): [%.1f, %.1f, %.1f]\n", c[0], c[1], c[2])
	fmt.printf("Equation: %.1fx^2 + %.1fx + %.1f\n", c[0], c[1], c[2])
}
