// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

stooge_sort :: proc(a: []int, i, j: int) {
	if a[j] < a[i] {
		a[i], a[j] = a[j], a[i]
	}
	if j - i > 1 {
		t := (j - i + 1) / 3
		stooge_sort(a, i, j - t)
		stooge_sort(a, i + t, j)
		stooge_sort(a, i, j - t)
	}
}

show :: proc(a: []int) {
	for v, k in a {
		fmt.print(v)
		fmt.print(k == len(a) - 1 ? "\n" : " ")
	}
}

main :: proc() {
	a := [?]int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	show(a[:])
	stooge_sort(a[:], 0, len(a) - 1)
	show(a[:])
}
