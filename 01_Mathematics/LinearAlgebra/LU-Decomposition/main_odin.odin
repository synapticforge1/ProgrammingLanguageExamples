// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

Matrix :: [dynamic][dynamic]f64

zeros :: proc(r, c: int) -> Matrix {
	m := make(Matrix, r)
	for i in 0 ..< r {
		m[i] = make([dynamic]f64, c)
	}
	return m
}

matrix_multiply :: proc(a, b: Matrix) -> Matrix {
	rows1, cols1 := len(a), len(a[0])
	rows2, cols2 := len(b), len(b[0])
	assert(cols1 == rows2, "Matrix dimensions do not match for multiplication")
	result := zeros(rows1, cols2)
	for i in 0 ..< rows1 {
		for j in 0 ..< cols2 {
			for k in 0 ..< rows2 {
				result[i][j] += a[i][k] * b[k][j]
			}
		}
	}
	return result
}

pivotize :: proc(m: Matrix) -> Matrix {
	n := len(m)
	im := zeros(n, n)
	for i in 0 ..< n {
		im[i][i] = 1.0
	}
	for i in 0 ..< n {
		max_val := m[i][i]
		row := i
		for j in i ..< n {
			if m[j][i] > max_val {
				max_val = m[j][i]
				row = j
			}
		}
		if i != row {
			im[i], im[row] = im[row], im[i]
		}
	}
	return im
}

lu :: proc(a: Matrix) -> (l, u, p: Matrix) {
	n := len(a)
	l = zeros(n, n)
	u = zeros(n, n)
	p = pivotize(a)
	a2 := matrix_multiply(p, a)

	for j in 0 ..< n {
		l[j][j] = 1.0
		for i in 0 ..< j + 1 {
			s1 := 0.0
			for k in 0 ..< i {
				s1 += u[k][j] * l[i][k]
			}
			u[i][j] = a2[i][j] - s1
		}
		for i in j ..< n {
			s2 := 0.0
			for k in 0 ..< j {
				s2 += u[k][j] * l[i][k]
			}
			l[i][j] = (a2[i][j] - s2) / u[j][j]
		}
	}
	return
}

// the title, then each row as "[ a  b  c ]" with every value fixed to prec decimals and right-aligned to width
print_matrix :: proc(title: string, m: Matrix, width, prec: int) {
	fmt.printf("\n%s\n", title)
	for row in m {
		sb := strings.builder_make()
		for x, j in row {
			if j > 0 {
				strings.write_string(&sb, "  ")
			}
			strings.write_string(&sb, fmt.tprintf("%*.*f", width, prec, x))
		}
		fmt.printf("[ %s ]\n", strings.to_string(sb))
	}
}

from_rows :: proc(rows: [][]f64) -> Matrix {
	m := zeros(len(rows), len(rows[0]))
	for r, i in rows {
		for v, j in r {
			m[i][j] = v
		}
	}
	return m
}

main :: proc() {
	a1 := from_rows({{1, 3, 5}, {2, 4, 7}, {1, 1, 0}})
	l1, u1, p1 := lu(a1)
	fmt.println("EXAMPLE 1:-")
	print_matrix("A:", a1, 1, 0)
	print_matrix("L:", l1, 7, 5)
	print_matrix("U:", u1, 8, 5)
	print_matrix("P:", p1, 1, 0)

	a2 := from_rows({{11, 9, 24, 2}, {1, 5, 2, 6}, {3, 17, 18, 1}, {2, 5, 7, 1}})
	l2, u2, p2 := lu(a2)
	fmt.println("\nEXAMPLE 2:-")
	print_matrix("A:", a2, 2, 0)
	print_matrix("L:", l2, 7, 5)
	print_matrix("U:", u2, 8, 5)
	print_matrix("P:", p2, 1, 0)
}
