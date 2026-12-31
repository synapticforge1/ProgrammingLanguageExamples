// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (the two matrices of main_py.py, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
// One-sided Jacobi method, standard library only; needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). The matrices are built in, so nothing is read from stdin.
module main

import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

type Matrix = [][]f64

// each value rounded to 14 significant digits (D74): the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up); ".0" on a whole number
fn fmt(x f64) string {
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.14g', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	if !s.contains('.') && !s.contains('e') {
		return s + '.0'
	}
	return s
}

fn mat_mul(a Matrix, b Matrix) Matrix {
	mut c := Matrix{len: a.len, init: []f64{len: b[0].len}}
	for i in 0 .. a.len {
		for k in 0 .. b.len {
			aik := a[i][k]
			if aik != 0.0 {
				for j in 0 .. b[0].len {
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

// svd returns (u, sigma, vt) with a = u * diag(sigma) * vt.
fn svd(a Matrix) (Matrix, []f64, Matrix) {
	m := a.len
	n := a[0].len
	mut w := a.clone() // becomes U * Sigma column by column
	mut v := Matrix{len: n, init: []f64{len: n}}
	for i in 0 .. n {
		v[i][i] = 1.0
	}
	// Sweep until all column pairs are orthogonal (max 100 sweeps).
	for _ in 0 .. 100 {
		mut off := 0.0
		for p in 0 .. n - 1 {
			for q := p + 1; q < n; q++ {
				mut alpha, mut beta, mut gamma := 0.0, 0.0, 0.0
				for i in 0 .. m {
					alpha += w[i][p] * w[i][p]
					beta += w[i][q] * w[i][q]
					gamma += w[i][p] * w[i][q]
				}
				off = math.max(off, math.abs(gamma))
				if alpha == 0.0 || beta == 0.0 || math.abs(gamma) <= 1e-14 * math.sqrt(alpha * beta) {
					continue
				}
				zeta := (beta - alpha) / (2.0 * gamma)
				t := math.copysign(1.0 / (math.abs(zeta) + math.sqrt(1.0 + zeta * zeta)), zeta)
				c := 1.0 / math.sqrt(1.0 + t * t)
				s := c * t
				for i in 0 .. m {
					wp := w[i][p]
					wq := w[i][q]
					w[i][p] = c * wp - s * wq
					w[i][q] = s * wp + c * wq
				}
				for i in 0 .. n {
					vp := v[i][p]
					vq := v[i][q]
					v[i][p] = c * vp - s * vq
					v[i][q] = s * vp + c * vq
				}
			}
		}
		if off < 1e-13 {
			break
		}
	}
	mut sigma := []f64{len: n}
	mut u := Matrix{len: m, init: []f64{len: n}}
	for j in 0 .. n {
		mut norm := 0.0
		for i in 0 .. m {
			norm += w[i][j] * w[i][j]
		}
		sigma[j] = math.sqrt(norm)
		if sigma[j] > 0.0 {
			for i in 0 .. m {
				u[i][j] = w[i][j] / sigma[j]
			}
		}
	}
	// Sort columns by singular value, descending (task's sample order).
	mut order := []int{len: n, init: index}
	order.sort_with_compare(fn [sigma] (a &int, b &int) int {
		return if sigma[*a] > sigma[*b] { -1 } else if sigma[*a] < sigma[*b] { 1 } else { 0 }
	})
	mut sorted_sigma := []f64{len: n}
	mut sorted_u := Matrix{len: m, init: []f64{len: n}}
	mut sorted_v := Matrix{len: n, init: []f64{len: n}}
	for new_j, old_j in order {
		sorted_sigma[new_j] = sigma[old_j]
		for i in 0 .. m {
			sorted_u[i][new_j] = u[i][old_j]
		}
		for i in 0 .. n {
			sorted_v[i][new_j] = v[i][old_j]
		}
	}
	// Sign convention: the first component of each U column that is larger than 1e-9 in size is positive.
	for j in 0 .. n {
		mut first := 0.0
		for i in 0 .. m {
			if math.abs(sorted_u[i][j]) > 1e-9 {
				first = sorted_u[i][j]
				break
			}
		}
		if first < 0.0 {
			for i in 0 .. m {
				sorted_u[i][j] = -sorted_u[i][j]
			}
			for i in 0 .. n {
				sorted_v[i][j] = -sorted_v[i][j]
			}
		}
	}
	return sorted_u, sorted_sigma, transpose(sorted_v)
}

fn row_text(row []f64) string {
	return '[' + row.map(fmt(it)).join(', ') + ']'
}

fn print_mat(mat Matrix) {
	for row in mat {
		println(row_text(row))
	}
}

fn main() {
	data := [
		Matrix([[3.0, 0.0], [4.0, 5.0]]),
		Matrix([[1.0, 2.0], [4.0, 5.0], [5.0, 3.0]]),
	]
	for idx, a in data {
		if idx > 0 {
			println('')
		}
		m := a.len
		n := a[0].len
		u, sigma, vt := svd(a)
		println('A (${m} x ${n}):')
		print_mat(a)
		println('\nU Factor:')
		print_mat(u)
		println('\nSingular Values:')
		println(row_text(sigma))
		println('\nVT Factor:')
		print_mat(vt)

		// Check: U * Sigma * V^T must reconstruct A.
		mut diag := Matrix{len: n, init: []f64{len: n}}
		for i in 0 .. n {
			diag[i][i] = sigma[i]
		}
		recon := mat_mul(mat_mul(u, diag), vt)
		mut max_err := 0.0
		for i in 0 .. m {
			for j in 0 .. n {
				max_err = math.max(max_err, math.abs(recon[i][j] - a[i][j]))
			}
		}
		println('\nU * Sigma * VT reproduces A: ' + if max_err < 1e-12 { 'yes' } else { 'no' })
	}
}
