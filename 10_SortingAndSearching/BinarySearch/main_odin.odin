// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

bsearch_i :: proc(a: []int, x: int) -> int {
	i, j := 0, len(a) - 1
	for i <= j {
		k := i + (j - i) / 2
		if a[k] == x {
			return k
		} else if a[k] < x {
			i = k + 1
		} else {
			j = k - 1
		}
	}
	return -1
}

bsearch_r :: proc(a: []int, x: int, i: int, j: int) -> int {
	if j < i {
		return -1
	}
	k := i + (j - i) / 2
	if a[k] == x {
		return k
	} else if a[k] < x {
		return bsearch_r(a, x, k + 1, j)
	}
	return bsearch_r(a, x, i, k - 1)
}

report :: proc(x: int, i: int) {
	if i >= 0 {
		fmt.printf("%d is at index %d.\n", x, i)
	} else {
		fmt.printf("%d is not found.\n", x)
	}
}

main :: proc() {
	a := []int{-31, 0, 1, 2, 2, 4, 65, 83, 99, 782}
	n := len(a)
	report(2, bsearch_i(a, 2))
	report(782, bsearch_i(a, 782))
	report(5, bsearch_r(a, 5, 0, n - 1))
	report(-31, bsearch_r(a, -31, 0, n - 1))
}
