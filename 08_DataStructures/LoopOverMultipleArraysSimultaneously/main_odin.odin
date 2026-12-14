// Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

a1 := [?]rune{'a', 'b', 'c'}
a2 := [?]rune{'A', 'B', 'C'}
a3 := [?]int{1, 2, 3}

main :: proc() {
	for i in 0..<len(a1) {
		fmt.printfln("%c%c%d", a1[i], a2[i], a3[i])
	}
}
