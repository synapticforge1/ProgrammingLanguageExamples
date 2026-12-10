// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

bead_sort :: proc(a: []int) {
	n := len(a)
	mx := a[0]
	for v in a {
		if v > mx {
			mx = v
		}
	}
	beads := make([]u8, n * mx)
	defer delete(beads)

	for i in 0 ..< n {
		for j in 0 ..< a[i] {
			beads[i * mx + j] = 1
		}
	}
	for j in 0 ..< mx {
		sum := 0
		for i in 0 ..< n {
			sum += int(beads[i * mx + j])
			beads[i * mx + j] = 0
		}
		for i := n - sum; i < n; i += 1 {
			beads[i * mx + j] = 1
		}
	}
	for i in 0 ..< n {
		j := 0
		for j < mx && beads[i * mx + j] == 1 {
			j += 1
		}
		a[i] = j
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
	x := []int{5, 3, 1, 7, 4, 1, 1, 20}
	show(x)
	bead_sort(x)
	show(x)
}
