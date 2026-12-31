// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

N :: 3

transpose :: proc(m: [N][N]int) -> [N][N]int {
	t: [N][N]int
	for col in 0 ..< N {
		for row in 0 ..< N {
			t[col][row] = m[row][col]
		}
	}
	return t
}

print_matrix :: proc(label: string, m: [N][N]int) {
	fmt.printf("%s:\n", label)
	for row in m {
		fmt.printf("  %v\n", row)
	}
	fmt.println()
}

main :: proc() {
	lls := [N][N]int{{1, 2, 3}, {4, 5, 6}, {7, 8, 9}}
	print_matrix("Original", lls)
	print_matrix("Transposed", transpose(lls))
}
