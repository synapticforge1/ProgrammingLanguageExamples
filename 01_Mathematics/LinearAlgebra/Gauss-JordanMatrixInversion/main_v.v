// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py: the two matrices A and B instead of the Hilbert matrix, numpy-style brackets, one space between width-10 values; the error check against the Hilbert inverse is left out). See ATTRIBUTION.md.
import math

// Inverts an n x n matrix by Gauss-Jordan elimination with partial
// pivoting on the augmented matrix [A | I].
fn invert(a [][]f64) [][]f64 {
	n := a.len
	mut aug := [][]f64{cap: n}
	for i in 0 .. n {
		mut row := []f64{cap: 2 * n}
		row << a[i]
		for j in 0 .. n {
			row << if i == j { 1.0 } else { 0.0 }
		}
		aug << row
	}
	for col in 0 .. n {
		mut piv := col
		for r in col + 1 .. n {
			if math.abs(aug[r][col]) > math.abs(aug[piv][col]) {
				piv = r
			}
		}
		aug[col], aug[piv] = aug[piv], aug[col]
		d := aug[col][col]
		for j in 0 .. 2 * n {
			aug[col][j] /= d
		}
		for r in 0 .. n {
			if r != col && aug[r][col] != 0 {
				f := aug[r][col]
				for j in 0 .. 2 * n {
					aug[r][j] -= f * aug[col][j]
				}
			}
		}
	}
	mut inv := [][]f64{cap: n}
	for i in 0 .. n {
		inv << aug[i][n..].clone()
	}
	return inv
}

// one value as C's %10.6f: V's ${x:10.6f} rounds the same way for these values
fn show(title string, m [][]f64) {
	println(title)
	println('')
	n := m.len
	for i in 0 .. n {
		open := if i == 0 { '[[' } else { ' [' }
		close := if i == n - 1 { ']]' } else { ']' }
		println(open + m[i].map('${it:10.6f}').join(' ') + close)
	}
	println('')
}

fn main() {
	a := [[1.0, 2.0, 3.0], [4.0, 1.0, 6.0], [7.0, 8.0, 9.0]]
	show('Inverse of A is :', invert(a))
	b := [[2.0, -1.0, 0.0], [-1.0, 2.0, -1.0], [0.0, -1.0, 2.0]]
	show('Inverse of B is :', invert(b))
}
