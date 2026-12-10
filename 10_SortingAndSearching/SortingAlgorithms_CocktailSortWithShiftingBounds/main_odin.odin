// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

sort_array :: proc(a: []int) {
	b := 0
	e := len(a) - 1
	for b <= e {
		nb := e
		ne := b
		for i := b; i < e; i += 1 {
			if a[i] > a[i + 1] {
				a[i], a[i + 1] = a[i + 1], a[i]
				ne = i
			}
		}
		e = ne
		for i := e - 1; i >= b; i -= 1 {
			if a[i] > a[i + 1] {
				a[i], a[i + 1] = a[i + 1], a[i]
				nb = i
			}
		}
		b = nb + 1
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
	a := []int{7, 6, 5, 9, 8, 4, 3, 1, 2, 0}
	show(a)
	sort_array(a)
	show(a)
}
