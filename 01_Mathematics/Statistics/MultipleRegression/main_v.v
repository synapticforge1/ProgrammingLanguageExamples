// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC code has other weights from the 11th on; the residual sum of squares it also prints is left out.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
// Ordinary least squares beta = (X^T X)^-1 X^T y, computed by forming
// the normal equations and solving them with Gauss-Jordan inversion.
// Example (the Wikipedia OLS data used by other entries): weight as a
// quadratic function of height for 15 people.
import math

fn transpose(a [][]f64) [][]f64 {
	mut t := [][]f64{len: a[0].len, init: []f64{len: a.len}}
	for i in 0 .. a.len {
		for j in 0 .. a[0].len {
			t[j][i] = a[i][j]
		}
	}
	return t
}

fn matmul(a [][]f64, b [][]f64) [][]f64 {
	mut c := [][]f64{len: a.len, init: []f64{len: b[0].len}}
	for i in 0 .. a.len {
		for k in 0 .. b.len {
			for j in 0 .. b[0].len {
				c[i][j] += a[i][k] * b[k][j]
			}
		}
	}
	return c
}

fn invert(a [][]f64) [][]f64 {
	n := a.len
	mut aug := [][]f64{cap: n}
	for i in 0 .. n {
		mut row := a[i].clone()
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

fn ols(x [][]f64, y []f64) []f64 {
	xt := transpose(x)
	xtx_inv := invert(matmul(xt, x))
	mut ycol := [][]f64{cap: y.len}
	for v in y {
		ycol << [v]
	}
	return matmul(xtx_inv, matmul(xt, ycol)).map(it[0])
}

fn main() {
	height := [1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, 1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80,
		1.83]
	weight := [52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93, 61.29, 63.11, 64.47, 66.28, 68.10,
		69.92, 72.19, 74.46]
	// Design matrix [1, h, h^2]: weight ~ beta0 + beta1*h + beta2*h^2.
	mut x := [][]f64{cap: height.len}
	for h in height {
		x << [1.0, h, h * h]
	}
	beta := ols(x, weight)
	// Note (ARM): the C compiler that V calls fuses a * b + c into one rounding step there, which changes the digits from the
	// 8th decimal on (128.8128035771, without it 128.8128035860); the 4 printed decimals stay the same.
	println('[' + beta.map('${it:.4f}').join(' ') + ']')
}
