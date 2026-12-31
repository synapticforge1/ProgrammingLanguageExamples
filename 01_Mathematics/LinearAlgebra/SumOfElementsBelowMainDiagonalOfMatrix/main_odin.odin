// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

sum_below_diagonal :: proc(m: [][5]int) -> int {
	sum := 0
	for i in 1 ..< len(m) {
		for j in 0 ..< i {
			sum += m[i][j]
		}
	}
	return sum
}

main :: proc() {
	m := [?][5]int{
		{1, 3, 7, 8, 10},
		{2, 4, 16, 14, 4},
		{3, 1, 9, 18, 11},
		{12, 14, 17, 18, 20},
		{7, 1, 3, 9, 5},
	}
	fmt.println(sum_below_diagonal(m[:]))
}
