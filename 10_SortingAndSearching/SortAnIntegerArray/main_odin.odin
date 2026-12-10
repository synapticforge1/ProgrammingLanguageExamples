// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"

show :: proc(nums: []int) {
	for n, i in nums {
		if i > 0 {
			fmt.print(" ")
		}
		fmt.print(n)
	}
	fmt.println()
}

main :: proc() {
	nums := []int{2, 4, 3, 1, 2}
	show(nums)
	slice.sort(nums)
	show(nums)
}
