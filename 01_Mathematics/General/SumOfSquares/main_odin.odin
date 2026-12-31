// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

sum_squares :: proc(a: []int) -> int {
	sum := 0
	for x in a {
		sum += x * x
	}
	return sum
}

main :: proc() {
	v := [?]int{1, 2, 3, 4, 5}
	fmt.println(sum_squares(v[:]))
	fmt.println(sum_squares(v[:]))
	fmt.println(sum_squares(v[:]))
	fmt.println(sum_squares(nil))
}
