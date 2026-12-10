// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

bubblesort :: proc(a: []int) {
	for item_count := len(a) - 1; ; item_count -= 1 {
		has_changed := false
		for index := 0; index < item_count; index += 1 {
			if a[index] > a[index+1] {
				a[index], a[index+1] = a[index+1], a[index]
				has_changed = true
			}
		}
		if !has_changed {
			break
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
	show(list[:])
	bubblesort(list[:])
	show(list[:])
}
