// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

flip :: proc(a: []int, k: int) {
	lo, hi := 0, k
	for lo < hi {
		a[lo], a[hi] = a[hi], a[lo]
		lo += 1
		hi -= 1
	}
}

pancake_sort :: proc(a: []int) {
	for top := len(a); top > 1; top -= 1 {
		mx := 0
		for i := 1; i < top; i += 1 {
			if a[i] > a[mx] {
				mx = i
			}
		}
		if mx != top - 1 {
			if mx > 0 {
				flip(a, mx)
			}
			flip(a, top - 1)
		}
	}
}

print_array :: proc(a: []int) {
	for v, i in a {
		if i > 0 {
			fmt.print(" ")
		}
		fmt.print(v)
	}
	fmt.println()
}

main :: proc() {
	a := [?]int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	print_array(a[:])
	pancake_sort(a[:])
	print_array(a[:])
}
