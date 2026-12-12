// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

selection_sort :: proc(a: []int) {
	last := len(a) - 1
	for i in 0 ..< last {
		a_min := a[i]
		i_min := i
		for j in i + 1 ..< len(a) {
			if a[j] < a_min {
				a_min = a[j]
				i_min = j
			}
		}
		a[i], a[i_min] = a_min, a[i]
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
	a := []int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	show(a)
	selection_sort(a)
	show(a)
}
