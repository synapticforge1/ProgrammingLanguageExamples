// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: a square matrix skips its last column (as main_py.py), so Q and R carry the same signs as the
// other languages; the polynomial fit (task 2) is added; values print rounded to 6 decimals in Python repr form (D74).
module main

import math

type Matrix = [][]f64

fn identity(n int) Matrix {
	mut m := Matrix{len: n, init: []f64{len: n}}
	for i in 0 .. n {
		m[i][i] = 1.0
	}
	return m
}

fn mat_mul(a Matrix, b Matrix) Matrix {
	rows, inner, cols := a.len, b.len, b[0].len
	mut c := Matrix{len: rows, init: []f64{len: cols}}
	for i in 0 .. rows {
		for k in 0 .. inner {
			aik := a[i][k]
			if aik != 0.0 {
				for j in 0 .. cols {
					c[i][j] += aik * b[k][j]
				}
			}
		}
	}
	return c
}

fn transpose(a Matrix) Matrix {
	mut t := Matrix{len: a[0].len, init: []f64{len: a.len}}
	for i, row in a {
		for j, v in row {
			t[j][i] = v
		}
	}
	return t
}

// householder_qr returns (Q, R) with A = Q * R, Q orthogonal, R upper
// triangular, using one Householder reflector per column as specified
// in the task description (u = a + sign(a1) * ||a|| * e1, v = u / u1).
fn householder_qr(a Matrix) (Matrix, Matrix) {
	m := a.len
	n := a[0].len
	mut r := a.clone()
	mut q := identity(m)
	last := if m == n { n - 1 } else { n }
	for k in 0 .. last {
		// Column k below (and at) the diagonal.
		mut norm := 0.0
		for i := k; i < m; i++ {
			norm += r[i][k] * r[i][k]
		}
		norm = math.sqrt(norm)
		if norm == 0.0 {
			continue
		}
		sign := if r[k][k] < 0.0 { -1.0 } else { 1.0 }
		u1 := r[k][k] + sign * norm
		if u1 == 0.0 {
			continue
		}
		mut v := []f64{len: m - k}
		v[0] = 1.0
		for i := k + 1; i < m; i++ {
			v[i - k] = r[i][k] / u1
		}
		mut vv := 0.0
		for x in v {
			vv += x * x
		}
		tau := 2.0 / vv
		// R <- H * R and Q <- Q * H over the trailing submatrix.
		for j := k; j < n; j++ {
			mut s := 0.0
			for i := k; i < m; i++ {
				s += v[i - k] * r[i][j]
			}
			s *= tau
			for i := k; i < m; i++ {
				r[i][j] -= s * v[i - k]
			}
		}
		for i in 0 .. m {
			mut s := 0.0
			for j := k; j < m; j++ {
				s += q[i][j] * v[j - k]
			}
			s *= tau
			for j := k; j < m; j++ {
				q[i][j] -= s * v[j - k]
			}
		}
	}
	return q, r
}

// Python repr of round(x, 6); -0.0 shows as 0.0
fn fmt_num(x f64) string {
	mut s := '${x:.6f}'
	for s.ends_with('0') && !s.ends_with('.0') {
		s = s[..s.len - 1]
	}
	return if s == '-0.0' { '0.0' } else { s }
}

fn print_row(row []f64) {
	mut parts := []string{cap: row.len}
	for v in row {
		parts << fmt_num(v)
	}
	println('[' + parts.join(' ') + ']')
}

fn print_mat(m Matrix) {
	for row in m {
		print_row(row)
	}
}

// Task 2: least squares by QR (Q^T b, then back substitution on R)
fn polyfit(x []f64, y []f64, n int) []f64 {
	mut a := Matrix{len: x.len, init: []f64{len: n + 1}}
	for i in 0 .. x.len {
		mut p := 1.0
		for j in 0 .. n + 1 {
			a[i][j] = p
			p *= x[i]
		}
	}
	q, r := householder_qr(a)
	mut qtb := []f64{len: n + 1}
	for i in 0 .. n + 1 {
		mut s := 0.0
		for k in 0 .. x.len {
			s += q[k][i] * y[k]
		}
		qtb[i] = s
	}
	mut sol := []f64{len: n + 1}
	for i := n; i >= 0; i-- {
		mut s := 0.0
		for j in i + 1 .. n + 1 {
			s += r[i][j] * sol[j]
		}
		sol[i] = (qtb[i] - s) / r[i][i]
	}
	return sol
}

fn main() {
	a := Matrix([[12.0, -51.0, 4.0], [6.0, 167.0, -68.0], [-4.0, 24.0, -41.0]])
	q, r := householder_qr(a)
	println('q:')
	print_mat(q)
	println('r:')
	print_mat(r)

	x := [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0]
	y := [1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0]
	println('\npolyfit:')
	print_row(polyfit(x, y, 2))
}
