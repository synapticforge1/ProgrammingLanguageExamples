// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

comb :: proc(n, m: int, s: []int, i, next: int) {
	last := m - 1
	for j := next; j < n; j += 1 {
		s[i] = j
		if i == last {
			for v, k in s {
				if k > 0 {
					fmt.print(" ")
				}
				fmt.print(v)
			}
			fmt.println()
		} else {
			comb(n, m, s, i + 1, j + 1)
		}
	}
}

main :: proc() {
	s := make([]int, 3)
	defer delete(s)
	comb(5, 3, s, 0, 0)
}
