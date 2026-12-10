// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

merge_sort :: proc(a: []int, s: []int) {
	if len(a) < 2 {
		return
	}
	mid := len(a) / 2
	merge_sort(a[:mid], s)
	merge_sort(a[mid:], s)
	if a[mid-1] <= a[mid] {
		return
	}
	// merge step, with the copy-half optimization
	copy(s, a[:mid])
	l, r := 0, mid
	for i := 0; ; i += 1 {
		if s[l] <= a[r] {
			a[i] = s[l]
			l += 1
			if l == mid {
				break
			}
		} else {
			a[i] = a[r]
			r += 1
			if r == len(a) {
				copy(a[i+1:], s[l:mid])
				break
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
	list := [?]int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	scratch: [len(list)/2 + 1]int // scratch space for merge step
	show(list[:])
	merge_sort(list[:], scratch[:])
	show(list[:])
}
