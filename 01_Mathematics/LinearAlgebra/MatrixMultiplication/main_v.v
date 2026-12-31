// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (the matrices and the "[%8.2f, ...]" rows of main_py.py). See ATTRIBUTION.md.
module main

fn mat_mul(a [][]f64, b [][]f64) [][]f64 {
	rows := a.len
	inner := b.len
	cols := b[0].len
	mut c := [][]f64{len: rows, init: []f64{len: cols}}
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

fn print_mat(m [][]f64) {
	for row in m {
		mut parts := []string{cap: row.len}
		for v in row {
			parts << '${v:8.2f}'
		}
		println('[' + parts.join(', ') + ']')
	}
}

fn main() {
	a := [[-1.0, 1.0, 4.0], [6.0, -4.0, 2.0], [-3.0, 5.0, 0.0], [3.0, 7.0, -2.0]]
	b := [[-1.0, 1.0, 4.0, 8.0], [6.0, 9.0, 10.0, 2.0], [11.0, -4.0, 5.0, -3.0]]
	print_mat(mat_mul(a, b))
}
