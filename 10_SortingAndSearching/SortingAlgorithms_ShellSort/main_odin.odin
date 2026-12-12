// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

shell_sort :: proc(a: []int) {
	inc := len(a) / 2
	for inc > 0 {
		for i := inc; i < len(a); i += 1 {
			j, temp := i, a[i]
			for ; j >= inc && a[j-inc] > temp; j -= inc {
				a[j] = a[j-inc]
			}
			a[j] = temp
		}
		inc = (inc + 1) * 5 / 11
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
	a := []int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	show(a)
	shell_sort(a)
	show(a)
}
