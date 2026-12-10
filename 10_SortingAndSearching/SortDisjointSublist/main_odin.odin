// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

// yes, bubble sort
bubble_sort :: proc(idx: []int, buf: []int) {
	for i in 0 ..< len(idx) {
		for j in i + 1 ..< len(idx) {
			if idx[j] < idx[i] {
				idx[j], idx[i] = idx[i], idx[j]
			}
		}
	}
	for i in 0 ..< len(idx) {
		for j in i + 1 ..< len(idx) {
			if buf[idx[j]] < buf[idx[i]] {
				buf[idx[j]], buf[idx[i]] = buf[idx[i]], buf[idx[j]]
			}
		}
	}
}

main :: proc() {
	values := [8]int{7, 6, 5, 4, 3, 2, 1, 0}
	idx := [3]int{6, 1, 7}

	bubble_sort(idx[:], values[:])

	fmt.print("[")
	for v, i in values {
		if i > 0 {
			fmt.print(", ")
		}
		fmt.print(v)
	}
	fmt.println("]")
}
