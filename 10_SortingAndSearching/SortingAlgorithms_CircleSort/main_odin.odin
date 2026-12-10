// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

circle_sort :: proc(a: []int, lo_in, hi_in, swaps_in: int) -> int {
	lo, hi, swaps := lo_in, hi_in, swaps_in
	if lo == hi {
		return swaps
	}
	high, low := hi, lo
	mid := (hi - lo) / 2
	for lo < hi {
		if a[lo] > a[hi] {
			a[lo], a[hi] = a[hi], a[lo]
			swaps += 1
		}
		lo += 1
		hi -= 1
	}
	if lo == hi {
		if a[lo] > a[hi + 1] {
			a[lo], a[hi + 1] = a[hi + 1], a[lo]
			swaps += 1
		}
	}
	swaps = circle_sort(a, low, low + mid, swaps)
	swaps = circle_sort(a, low + mid + 1, high, swaps)
	return swaps
}

sort_array :: proc(a: []int) {
	for circle_sort(a, 0, len(a) - 1, 0) != 0 {
		// empty block
	}
}

show :: proc(a: []int) {
	for v, i in a {
		if i > 0 {
			fmt.print(" ")
		}
		fmt.print(v)
	}
	fmt.println()
}

main :: proc() {
	a := []int{5, -1, 101, -4, 0, 1, 8, 6, 2, 3}
	show(a)
	sort_array(a)
	show(a)
}
