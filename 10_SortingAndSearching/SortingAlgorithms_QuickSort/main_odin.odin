// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

quicksort :: proc(A: []int) {
	if len(A) < 2 do return

	pivot := A[len(A) / 2]

	i, j := 0, len(A) - 1
	for ; ; {
		for A[i] < pivot do i += 1
		for A[j] > pivot do j -= 1

		if i >= j do break

		A[i], A[j] = A[j], A[i]
		i += 1
		j -= 1
	}

	quicksort(A[:i])
	quicksort(A[i:])
}

show :: proc(A: []int) {
	for v, k in A {
		fmt.print(v)
		fmt.print(k == len(A) - 1 ? "\n" : " ")
	}
}

main :: proc() {
	a := [?]int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	show(a[:])
	quicksort(a[:])
	show(a[:])
}
