// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Deterministic LCG shared by every language version of this example.
package main

import "core:fmt"

state: u32 = 12345

rnd :: proc() -> u32 {
	state = state * 1664525 + 1013904223
	return state >> 16
}

is_sorted :: proc(a: []int) -> bool {
	for i in 1 ..< len(a) {
		if a[i] < a[i - 1] do return false
	}
	return true
}

shuffle :: proc(a: []int) {
	for i := len(a) - 1; i >= 1; i -= 1 {
		j := int(rnd()) % (i + 1)
		a[i], a[j] = a[j], a[i]
	}
}

bogosort :: proc(a: []int) {
	for !is_sorted(a) do shuffle(a)
}

show :: proc(a: []int) {
	for v, i in a {
		if i > 0 do fmt.print(" ")
		fmt.print(v)
	}
	fmt.println()
}

main :: proc() {
	numbers := [6]int{4, 2, 5, 1, 3, 2}
	show(numbers[:])
	bogosort(numbers[:])
	show(numbers[:])
}
