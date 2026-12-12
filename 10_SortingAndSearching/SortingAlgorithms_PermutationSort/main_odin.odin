// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

next_permutation :: proc(a: []int) {
	n := len(a)
	i := n - 2
	for i >= 0 && a[i] >= a[i+1] {
		i -= 1
	}
	if i < 0 {
		for lo, hi := 0, n-1; lo < hi; lo, hi = lo+1, hi-1 {
			a[lo], a[hi] = a[hi], a[lo]
		}
		return
	}
	j := n - 1
	for a[j] <= a[i] {
		j -= 1
	}
	a[i], a[j] = a[j], a[i]
	for lo, hi := i+1, n-1; lo < hi; lo, hi = lo+1, hi-1 {
		a[lo], a[hi] = a[hi], a[lo]
	}
}

in_order :: proc(a: []int) -> bool {
	for i := 1; i < len(a); i += 1 {
		if a[i-1] > a[i] {
			return false
		}
	}
	return true
}

permutation_sort :: proc(a: []int) {
	for !in_order(a) {
		next_permutation(a)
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
	list := [?]int{4, 65, 2, -31, 0, 99, 2, 83}
	show(list[:])
	permutation_sort(list[:])
	show(list[:])
}
