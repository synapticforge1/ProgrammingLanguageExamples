// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	row, col := 4, 5

	// allocate composed 2d array
	a := make([][]int, row)
	for i in 0 ..< row {
		a[i] = make([]int, col)
	}

	// assign
	for i in 0 ..< row {
		for j in 0 ..< col {
			a[i][j] = 1 + i + j
		}
	}

	// retrieve
	for r in a {
		fmt.print("[ ")
		for v, j in r {
			if j > 0 {
				fmt.print(", ")
			}
			fmt.print(v)
		}
		fmt.println(" ]")
	}

	// release the memory
	for r in a {
		delete(r)
	}
	delete(a)
}
