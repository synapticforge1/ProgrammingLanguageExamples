// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Least-squares polynomial fit through the normal equations, solved by
// Gaussian elimination with partial pivoting. For the task's example
// data the exact answer is 3x^2 + 2x + 1, i.e. coefficients (3, 2, 1).
// Standard library only.
module main

import math

// solve returns x with a * x = b (a square, non-singular), using
// Gaussian elimination with partial pivoting.
fn solve(a [][]f64, b []f64) []f64 {
	n := b.len
	mut m := a.clone()
	mut x := b.clone()
	for col in 0 .. n {
		mut piv := col
		for r := col + 1; r < n; r++ {
			if math.abs(m[r][col]) > math.abs(m[piv][col]) {
				piv = r
			}
		}
		if piv != col {
			m[col], m[piv] = m[piv], m[col]
			x[col], x[piv] = x[piv], x[col]
		}
		for r := col + 1; r < n; r++ {
			factor := m[r][col] / m[col][col]
			for c := col; c < n; c++ {
				m[r][c] -= factor * m[col][c]
			}
			x[r] -= factor * x[col]
		}
	}
	mut out := []f64{len: n}
	for i := n - 1; i >= 0; i-- {
		mut s := x[i]
		for c := i + 1; c < n; c++ {
			s -= m[i][c] * out[c]
		}
		out[i] = s / m[i][i]
	}
	return out
}

// polyfit returns the coefficients (highest degree first) of the
// degree-`degree` polynomial minimising the squared error on (xs, ys).
fn polyfit(xs []f64, ys []f64, degree int) []f64 {
	m := degree + 1
	// Powers of x, computed once: xp[k][i] = xs[i]^k.
	mut xp := [][]f64{len: 2 * degree + 1, init: []f64{len: xs.len, init: 1.0}}
	for k in 1 .. xp.len {
		for i, v in xs {
			xp[k][i] = xp[k - 1][i] * v
		}
	}
	// Normal equations: A[p][q] = sum_i x_i^(p+q), b[p] = sum_i y_i x_i^p.
	mut a := [][]f64{len: m, init: []f64{len: m}}
	mut b := []f64{len: m}
	for p in 0 .. m {
		for q in 0 .. m {
			mut s := 0.0
			for i in 0 .. xs.len {
				s += xp[p + q][i]
			}
			a[p][q] = s
		}
		mut s := 0.0
		for i, y in ys {
			s += y * xp[p][i]
		}
		b[p] = s
	}
	asc := solve(a, b) // ascending powers: b[0] + b[1] x + ...
	return asc.reverse()
}

fn main() {
	xs := [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0]
	ys := [1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0]
	coeffs := polyfit(xs, ys, 2)
	s := coeffs.map('${it:.1f}')
	println('Coefficients (High to Low): [${s.join(', ')}]')
	println('Equation: ${s[0]}x^2 + ${s[1]}x + ${s[2]}')
}
