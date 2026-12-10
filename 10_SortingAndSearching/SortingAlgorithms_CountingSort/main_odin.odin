// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

counting_sort :: proc(a: []int, a_min, a_max: int) {
	count := make([]int, a_max - a_min + 1)
	defer delete(count)
	for x in a {
		count[x - a_min] += 1
	}
	z := 0
	for c, i in count {
		for n := c; n > 0; n -= 1 {
			a[z] = i + a_min
			z += 1
		}
	}
}

sort_array :: proc(a: []int) {
	counting_sort(a, -1000, 1000)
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
	a := [?]int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	show(a[:])
	sort_array(a[:])
	show(a[:])
}
