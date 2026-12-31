// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

N :: 3

Matrix :: [N][2 * N]f64

// reduced row echelon form, in place
to_reduced_row_echelon_form :: proc(m: ^Matrix) {
	lead := 0
	row_count := N
	col_count := 2 * N
	for r in 0 ..< row_count {
		if col_count <= lead {
			return
		}
		i := r
		for m[i][lead] == 0 {
			i += 1
			if row_count == i {
				i = r
				lead += 1
				if col_count == lead {
					return
				}
			}
		}
		m[i], m[r] = m[r], m[i]
		div := m[r][lead]
		if div != 0 {
			for j in 0 ..< col_count {
				m[r][j] /= div
			}
		}
		for k in 0 ..< row_count {
			if k != r {
				mult := m[k][lead]
				for j in 0 ..< col_count {
					m[k][j] -= m[r][j] * mult
				}
			}
		}
		lead += 1
	}
}

inverse :: proc(a: [N][N]f64) -> [N][N]f64 {
	aug: Matrix
	for i in 0 ..< N {
		for j in 0 ..< N {
			aug[i][j] = a[i][j]
		}
		// augment by identity matrix to the right
		aug[i][i + N] = 1.0
	}
	to_reduced_row_echelon_form(&aug)
	inv: [N][N]f64
	for i in 0 ..< N {
		for j in 0 ..< N {
			inv[i][j] = aug[i][j + N]
		}
	}
	return inv
}

printf :: proc(m: [N][N]f64, title: string) {
	fmt.println(title)
	fmt.println()
	for r in 0 ..< N {
		fmt.print(r == 0 ? "[[" : " [")
		for c in 0 ..< N {
			if c > 0 {
				fmt.print(" ")
			}
			fmt.printf("%10.6f", m[r][c])
		}
		fmt.println(r == N - 1 ? "]]" : "]")
	}
	fmt.println()
}

main :: proc() {
	a := [N][N]f64{{1.0, 2.0, 3.0}, {4.0, 1.0, 6.0}, {7.0, 8.0, 9.0}}
	printf(inverse(a), "Inverse of A is :")

	b := [N][N]f64{{2.0, -1.0, 0.0}, {-1.0, 2.0, -1.0}, {0.0, -1.0, 2.0}}
	printf(inverse(b), "Inverse of B is :")
}
