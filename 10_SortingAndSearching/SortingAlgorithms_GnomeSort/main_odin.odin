// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

gnome_sort :: proc(a: []int) {
	i, j := 1, 2
	for i < len(a) {
		if a[i-1] > a[i] {
			a[i-1], a[i] = a[i], a[i-1]
			i -= 1
			if i > 0 {
				continue
			}
		}
		i = j
		j += 1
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
	show(list[:])
	gnome_sort(list[:])
	show(list[:])
}
