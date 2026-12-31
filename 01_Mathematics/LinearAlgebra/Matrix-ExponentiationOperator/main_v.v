// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (matrix [[3, 2], [2, 1]], powers 0 to 10, width-5 table). See ATTRIBUTION.md.
// Matrix exponentiation for integer matrices: the multiplication
// operator is overloaded for a Matrix struct, and pow() applies
// binary exponentiation (repeated squaring).

struct Matrix {
	data [][]i64
}

fn (a Matrix) * (b Matrix) Matrix {
	n, inner, m := a.data.len, b.data.len, b.data[0].len
	mut out := [][]i64{len: n, init: []i64{len: m}}
	for i in 0 .. n {
		for k in 0 .. inner {
			for j in 0 .. m {
				out[i][j] += a.data[i][k] * b.data[k][j]
			}
		}
	}
	return Matrix{out}
}

fn identity(n int) Matrix {
	mut d := [][]i64{len: n, init: []i64{len: n}}
	for i in 0 .. n {
		d[i][i] = 1
	}
	return Matrix{d}
}

// Binary exponentiation: base^exp for exp >= 0.
fn (base Matrix) pow(exp int) Matrix {
	mut result := identity(base.data.len)
	mut b := base
	mut e := exp
	for e > 0 {
		if e % 2 == 1 {
			result = result * b
		}
		e /= 2
		if e > 0 {
			b = b * b
		}
	}
	return result
}

fn (m Matrix) str() string {
	mut lines := []string{}
	for row in m.data {
		mut cells := []string{}
		for c in row {
			cells << '${c:5}'
		}
		lines << cells.join(' ')
	}
	return lines.join('\n')
}

fn main() {
	m := Matrix{[[i64(3), 2], [i64(2), 1]]}
	for i in 0 .. 11 {
		println('\n${i}:')
		println(m.pow(i))
	}
}
