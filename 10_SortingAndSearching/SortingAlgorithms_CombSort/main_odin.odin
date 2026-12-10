// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

sort_array :: proc(a: []int) {
	n := len(a)
	gap := n
	swapped := true
	for gap > 1 || swapped {
		gap = gap * 10 / 13
		if gap == 9 || gap == 10 {
			gap = 11
		}
		if gap < 1 {
			gap = 1
		}
		swapped = false
		for i, j := 0, gap; j < n; i, j = i + 1, j + 1 {
			if a[i] > a[j] {
				a[i], a[j] = a[j], a[i]
				swapped = true
			}
		}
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
	a := [10]int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	show(a[:])
	sort_array(a[:])
	show(a[:])
}
