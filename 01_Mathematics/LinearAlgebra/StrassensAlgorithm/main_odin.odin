// Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The matrices print like main_py.py (whole numbers after rounding).
package main

import "core:fmt"
import "core:math"
import "core:strings"

Matrix :: [][]f64

rows :: proc(m: Matrix) -> int { return len(m) }
cols :: proc(m: Matrix) -> int { return len(m[0]) }

make_matrix :: proc(r, c: int) -> Matrix {
	m := make(Matrix, r)
	for i in 0 ..< r {
		m[i] = make([]f64, c)
	}
	return m
}

add :: proc(a, b: Matrix) -> Matrix {
	assert(rows(a) == rows(b) && cols(a) == cols(b), "Matrices must have the same dimensions.")
	c := make_matrix(rows(a), cols(a))
	for i in 0 ..< rows(a) {
		for j in 0 ..< cols(a) {
			c[i][j] = a[i][j] + b[i][j]
		}
	}
	return c
}

sub :: proc(a, b: Matrix) -> Matrix {
	assert(rows(a) == rows(b) && cols(a) == cols(b), "Matrices must have the same dimensions.")
	c := make_matrix(rows(a), cols(a))
	for i in 0 ..< rows(a) {
		for j in 0 ..< cols(a) {
			c[i][j] = a[i][j] - b[i][j]
		}
	}
	return c
}

mul :: proc(a, b: Matrix) -> Matrix {
	assert(cols(a) == rows(b), "Cannot multiply these matrices.")
	c := make_matrix(rows(a), cols(b))
	for i in 0 ..< rows(a) {
		for j in 0 ..< cols(b) {
			for k in 0 ..< rows(b) {
				c[i][j] += a[i][k] * b[k][j]
			}
		}
	}
	return c
}

// Prints like Python: [[19, 22], [43, 50]]; every value is rounded to a whole number.
to_string :: proc(m: Matrix) -> string {
	sb := strings.builder_make()
	strings.write_string(&sb, "[")
	for row, i in m {
		if i > 0 {
			strings.write_string(&sb, ", ")
		}
		strings.write_string(&sb, "[")
		for v, j in row {
			if j > 0 {
				strings.write_string(&sb, ", ")
			}
			fmt.sbprintf(&sb, "%d", i64(math.round(v)))
		}
		strings.write_string(&sb, "]")
	}
	strings.write_string(&sb, "]")
	return strings.to_string(sb)
}

// Quarter k (0..3: top-left, top-right, bottom-left, bottom-right).
quarter :: proc(m: Matrix, k: int) -> Matrix {
	h := rows(m) / 2
	r0 := (k / 2) * h
	c0 := (k % 2) * h
	q := make_matrix(h, h)
	for i in 0 ..< h {
		for j in 0 ..< h {
			q[i][j] = m[r0 + i][c0 + j]
		}
	}
	return q
}

from_quarters :: proc(q: [4]Matrix) -> Matrix {
	h := rows(q[0])
	m := make_matrix(2 * h, 2 * h)
	for k in 0 ..< 4 {
		r0 := (k / 2) * h
		c0 := (k % 2) * h
		for i in 0 ..< h {
			for j in 0 ..< h {
				m[r0 + i][c0 + j] = q[k][i][j]
			}
		}
	}
	return m
}

strassen :: proc(a, b: Matrix) -> Matrix {
	assert(rows(a) == cols(a) && rows(b) == cols(b) && rows(a) == rows(b), "Matrices must be square and of equal size.")
	assert(rows(a) != 0 && (rows(a) & (rows(a) - 1)) == 0, "Size of matrices must be a power of two.")
	if rows(a) == 1 {
		return mul(a, b)
	}
	qa, qb: [4]Matrix
	for k in 0 ..< 4 {
		qa[k] = quarter(a, k)
		qb[k] = quarter(b, k)
	}
	p1 := strassen(sub(qa[1], qa[3]), add(qb[2], qb[3]))
	p2 := strassen(add(qa[0], qa[3]), add(qb[0], qb[3]))
	p3 := strassen(sub(qa[0], qa[2]), add(qb[0], qb[1]))
	p4 := strassen(add(qa[0], qa[1]), qb[3])
	p5 := strassen(qa[0], sub(qb[1], qb[3]))
	p6 := strassen(qa[3], sub(qb[2], qb[0]))
	p7 := strassen(add(qa[2], qa[3]), qb[0])
	q: [4]Matrix
	q[0] = add(sub(add(p1, p2), p4), p6)
	q[1] = add(p4, p5)
	q[2] = add(p6, p7)
	q[3] = sub(add(sub(p2, p3), p5), p7)
	return from_quarters(q)
}

main :: proc() {
	a := Matrix{{1, 2}, {3, 4}}
	b := Matrix{{5, 6}, {7, 8}}
	c := Matrix{{1, 1, 1, 1}, {2, 4, 8, 16}, {3, 9, 27, 81}, {4, 16, 64, 256}}
	d := Matrix{
		{4, -3, 4.0 / 3, -1.0 / 4},
		{-13.0 / 3, 19.0 / 4, -7.0 / 3, 11.0 / 24},
		{3.0 / 2, -2, 7.0 / 6, -1.0 / 4},
		{-1.0 / 6, 1.0 / 4, -1.0 / 6, 1.0 / 24},
	}
	e := Matrix{{1, 2, 3, 4}, {5, 6, 7, 8}, {9, 10, 11, 12}, {13, 14, 15, 16}}
	f := Matrix{{1, 0, 0, 0}, {0, 1, 0, 0}, {0, 0, 1, 0}, {0, 0, 0, 1}}

	fmt.println("Naive matrix multiplication:")
	fmt.printfln("  a * b = %s", to_string(mul(a, b)))
	fmt.printfln("  c * d = %s", to_string(mul(c, d)))
	fmt.printfln("  e * f = %s", to_string(mul(e, f)))
	fmt.println("Strassen's matrix multiplication:")
	fmt.printfln("  a * b = %s", to_string(strassen(a, b)))
	fmt.printfln("  c * d = %s", to_string(strassen(c, d)))
	fmt.printfln("  e * f = %s", to_string(strassen(e, f)))
}
