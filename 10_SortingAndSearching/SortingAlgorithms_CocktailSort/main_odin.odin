// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

cocktail_sort :: proc(a: []int) {
	last := len(a) - 1
	for {
		swapped := false
		for i := 0; i < last; i += 1 {
			if a[i] > a[i+1] {
				a[i], a[i+1] = a[i+1], a[i]
				swapped = true
			}
		}
		if !swapped {
			return
		}
		swapped = false
		for i := last - 1; i >= 0; i -= 1 {
			if a[i] > a[i+1] {
				a[i], a[i+1] = a[i+1], a[i]
				swapped = true
			}
		}
		if !swapped {
			return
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
	a := [?]int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	show(a[:])
	cocktail_sort(a[:])
	show(a[:])
}
