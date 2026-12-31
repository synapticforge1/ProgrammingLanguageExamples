// Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The page uses i64 entries and its own test matrices; f64 entries and the shared matrices are used here.

// Strassen's algorithm in V.
// Matrix multiplication with seven recursive products instead of
// eight, recursing down to 2x2 blocks (the task asks not to switch
// to the naive method before size 1 or 2). Non-power-of-two sizes
// are zero-padded to the next power of two.
// Entries are f64 here (the shared matrices hold fractions); the results print as whole numbers.
import math

type Matrix = [][]f64

fn zero_matrix(n int) Matrix {
	mut m := Matrix{}
	for _ in 0 .. n {
		m << []f64{len: n}
	}
	return m
}

fn add(a Matrix, b Matrix, sign f64) Matrix {
	n := a.len
	mut c := zero_matrix(n)
	for i in 0 .. n {
		for j in 0 .. n {
			c[i][j] = a[i][j] + sign * b[i][j]
		}
	}
	return c
}

fn quadrant(m Matrix, row0 int, col0 int, size int) Matrix {
	mut q := zero_matrix(size)
	for i in 0 .. size {
		for j in 0 .. size {
			q[i][j] = m[row0 + i][col0 + j]
		}
	}
	return q
}

fn naive_mul(a Matrix, b Matrix) Matrix {
	n := a.len
	mut c := zero_matrix(n)
	for i in 0 .. n {
		for k in 0 .. n {
			if a[i][k] != 0.0 {
				for j in 0 .. n {
					c[i][j] += a[i][k] * b[k][j]
				}
			}
		}
	}
	return c
}

fn strassen_rec(a Matrix, b Matrix) Matrix {
	n := a.len
	if n <= 2 {
		return naive_mul(a, b)
	}
	h := n / 2
	a11 := quadrant(a, 0, 0, h)
	a12 := quadrant(a, 0, h, h)
	a21 := quadrant(a, h, 0, h)
	a22 := quadrant(a, h, h, h)
	b11 := quadrant(b, 0, 0, h)
	b12 := quadrant(b, 0, h, h)
	b21 := quadrant(b, h, 0, h)
	b22 := quadrant(b, h, h, h)
	m1 := strassen_rec(add(a11, a22, 1), add(b11, b22, 1))
	m2 := strassen_rec(add(a21, a22, 1), b11)
	m3 := strassen_rec(a11, add(b12, b22, -1))
	m4 := strassen_rec(a22, add(b21, b11, -1))
	m5 := strassen_rec(add(a11, a12, 1), b22)
	m6 := strassen_rec(add(a21, a11, -1), add(b11, b12, 1))
	m7 := strassen_rec(add(a12, a22, -1), add(b21, b22, 1))
	mut c := zero_matrix(n)
	for i in 0 .. h {
		for j in 0 .. h {
			c[i][j] = m1[i][j] + m4[i][j] - m5[i][j] + m7[i][j]
			c[i][j + h] = m3[i][j] + m5[i][j]
			c[i + h][j] = m2[i][j] + m4[i][j]
			c[i + h][j + h] = m1[i][j] - m2[i][j] + m3[i][j] + m6[i][j]
		}
	}
	return c
}

fn next_pow2(n int) int {
	mut p := 1
	for p < n {
		p *= 2
	}
	return p
}

fn strassen(a Matrix, b Matrix) Matrix {
	n := a.len
	size := next_pow2(n)
	mut ap := zero_matrix(size)
	mut bp := zero_matrix(size)
	for i in 0 .. n {
		for j in 0 .. n {
			ap[i][j] = a[i][j]
			bp[i][j] = b[i][j]
		}
	}
	full := strassen_rec(ap, bp)
	return quadrant(full, 0, 0, n)
}

fn matrix_str(m Matrix) string {
	mut rows := []string{}
	for row in m {
		rows << '[' + row.map(int(math.round(it)).str()).join(', ') + ']'
	}
	return '[' + rows.join(', ') + ']'
}

fn main() {
	a := [[1.0, 2.0], [3.0, 4.0]]
	b := [[5.0, 6.0], [7.0, 8.0]]
	c := [[1.0, 1.0, 1.0, 1.0], [2.0, 4.0, 8.0, 16.0], [3.0, 9.0, 27.0, 81.0], [4.0, 16.0, 64.0, 256.0]]
	d := [[4.0, -3.0, 4.0 / 3.0, -1.0 / 4.0], [-13.0 / 3.0, 19.0 / 4.0, -7.0 / 3.0, 11.0 / 24.0],
		[3.0 / 2.0, -2.0, 7.0 / 6.0, -1.0 / 4.0], [-1.0 / 6.0, 1.0 / 4.0, -1.0 / 6.0, 1.0 / 24.0]]
	e := [[1.0, 2.0, 3.0, 4.0], [5.0, 6.0, 7.0, 8.0], [9.0, 10.0, 11.0, 12.0], [13.0, 14.0, 15.0, 16.0]]
	f := [[1.0, 0.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0], [0.0, 0.0, 1.0, 0.0], [0.0, 0.0, 0.0, 1.0]]

	println('Naive matrix multiplication:')
	println('  a * b = ${matrix_str(naive_mul(a, b))}')
	println('  c * d = ${matrix_str(naive_mul(c, d))}')
	println('  e * f = ${matrix_str(naive_mul(e, f))}')
	println("Strassen's matrix multiplication:")
	println('  a * b = ${matrix_str(strassen(a, b))}')
	println('  c * d = ${matrix_str(strassen(c, d))}')
	println('  e * f = ${matrix_str(strassen(e, f))}')
}
