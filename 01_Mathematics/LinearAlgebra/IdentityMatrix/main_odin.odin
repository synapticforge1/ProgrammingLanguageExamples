// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	n :: 5
	grid: [n][n]int
	for i in 0 ..< n {
		grid[i][i] = 1
	}
	fmt.print("\nIdentity_Matrix_n5: \n\n")
	for row in grid {
		fmt.print("[")
		for v, j in row {
			if j > 0 {
				fmt.print(", ")
			}
			fmt.print(v)
		}
		fmt.println("]")
	}
}
