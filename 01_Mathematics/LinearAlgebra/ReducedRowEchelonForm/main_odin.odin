// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

to_reduced_row_echelon_form :: proc(M: ^[3][4]f64) {
	row_count := 3
	column_count := 4
	lead := 0
	for r in 0 ..< row_count {
		if lead >= column_count {
			return
		}
		i := r
		for M[i][lead] == 0 {
			i += 1
			if i == row_count {
				i = r
				lead += 1
				if column_count == lead {
					return
				}
			}
		}
		M[i], M[r] = M[r], M[i]
		lv := M[r][lead]
		for j in 0 ..< column_count {
			M[r][j] = M[r][j] / lv
		}
		for k in 0 ..< row_count {
			if k != r {
				lv = M[k][lead]
				for j in 0 ..< column_count {
					M[k][j] = M[k][j] - lv * M[r][j]
				}
			}
		}
		lead += 1
	}
}

main :: proc() {
	mtx := [3][4]f64{
		{1, 2, -1, -4},
		{2, 3, -1, -11},
		{-2, 0, -3, 22},
	}
	to_reduced_row_echelon_form(&mtx)
	// %.1f: the values are whole numbers, and a negative zero keeps its sign
	for rw in mtx {
		fmt.printf("[")
		for v, j in rw {
			if j > 0 {
				fmt.printf(", ")
			}
			fmt.printf("%.1f", v)
		}
		fmt.printf("]\n")
	}
}
