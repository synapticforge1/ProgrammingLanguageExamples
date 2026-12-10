// Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

sift_down :: proc(a: []int, start, last: int) {
	root := start
	for root * 2 + 1 <= last {
		child := root * 2 + 1
		target := root
		if a[target] < a[child] {
			target = child
		}
		if child + 1 <= last && a[target] < a[child + 1] {
			target = child + 1
		}
		if target == root {
			return
		}
		a[root], a[target] = a[target], a[root]
		root = target
	}
}

heap_sort :: proc(a: []int) {
	n := len(a)
	for start := (n - 2) / 2; start >= 0; start -= 1 {
		sift_down(a, start, n - 1)
	}
	for last := n - 1; last > 0; last -= 1 {
		a[0], a[last] = a[last], a[0]
		sift_down(a, 0, last - 1)
	}
}

print_all :: proc(a: []int) {
	for v, i in a {
		if i > 0 {
			fmt.print(" ")
		}
		fmt.print(v)
	}
	fmt.println()
}

main :: proc() {
	data := [?]int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	print_all(data[:])
	heap_sort(data[:])
	print_all(data[:])
}
