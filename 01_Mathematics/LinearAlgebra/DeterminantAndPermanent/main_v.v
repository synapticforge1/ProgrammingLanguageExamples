// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (the four matrices of main_py.py) and its output format (show prints each f64 with .str(), which gives 12.0 for a whole number, like Python). See ATTRIBUTION.md.
// Note (ARM): the C compiler may fuse a * b + c into one rounding step, which changes digits printed here;
// `v -cflags -ffp-contract=off` turns that off. x64 builds do not fuse by default.
module main

import math

type Matrix = [][]f64

// det returns the determinant of a square matrix. It runs Gaussian
// elimination with partial pivoting, tracking the sign flips caused
// by row swaps; the determinant is the signed product of the pivots.
fn det(a Matrix) f64 {
	n := a.len
	mut m := a.clone()
	mut sign := 1.0
	mut result := 1.0
	for col in 0 .. n {
		// Partial pivot: largest absolute value in this column.
		mut piv := col
		for r := col + 1; r < n; r++ {
			if math.abs(m[r][col]) > math.abs(m[piv][col]) {
				piv = r
			}
		}
		if m[piv][col] == 0.0 {
			return 0.0 // singular matrix
		}
		if piv != col {
			m[col], m[piv] = m[piv], m[col]
			sign = -sign
		}
		pivot := m[col][col]
		result *= pivot
		for r := col + 1; r < n; r++ {
			factor := m[r][col] / pivot
			for c := col; c < n; c++ {
				m[r][c] -= factor * m[col][c]
			}
		}
	}
	return sign * result
}

// perm returns the permanent of a square matrix using Ryser's formula:
//   perm(A) = (-1)^n * sum over non-empty subsets S of columns of
//             (-1)^|S| * prod over rows i of (sum over j in S of A[i][j])
fn perm(a Matrix) f64 {
	n := a.len
	mut total := 0.0
	// Enumerate subsets as bitmasks 1 .. 2^n - 1.
	for mask in 1 .. (1 << n) {
		mut bits := 0
		mut prod := 1.0
		for i in 0 .. n {
			mut row_sum := 0.0
			for j in 0 .. n {
				if mask & (1 << j) != 0 {
					row_sum += a[i][j]
				}
			}
			prod *= row_sum
		}
		for j in 0 .. n {
			if mask & (1 << j) != 0 {
				bits++
			}
		}
		// (-1)^(n-|S|) already folds in Ryser's outer (-1)^n factor.
		if (n - bits) % 2 == 0 {
			total += prod
		} else {
			total -= prod
		}
	}
	return total
}

fn show(a Matrix) {
	println('m${a.len} -> ')
	println('  determinant = ${det(a).str()}')
	println('  permanent   = ${perm(a).str()}\n')
}

fn main() {
	show(Matrix([[1.0]]))
	show(Matrix([[1.0, 2.0], [3.0, 4.0]]))
	show(Matrix([[2.0, 9.0, 4.0], [7.0, 5.0, 3.0], [6.0, 1.0, 8.0]]))
	show(Matrix([[1.0, 2.0, 3.0, 4.0], [4.0, 5.0, 6.0, 7.0], [7.0, 8.0, 9.0, 10.0], [10.0, 11.0, 12.0, 13.0]]))
}
