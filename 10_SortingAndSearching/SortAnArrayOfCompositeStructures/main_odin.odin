// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"

Pair :: struct {
	name, value: string,
}

main :: proc() {
	pairs := []Pair{
		{"David", "Manager"}, {"Alice", "Sales"}, {"Joanna", "Director"},
		{"Henry", "Admin"}, {"Tim", "Sales"}, {"Juan", "Admin"},
	}
	slice.sort_by(pairs, proc(a, b: Pair) -> bool { return a.name < b.name })
	for p in pairs {
		fmt.printf("%-6s : %s\n", p.name, p.value)
	}
}
