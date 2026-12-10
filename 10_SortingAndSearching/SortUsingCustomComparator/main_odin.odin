// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"
import "core:strings"

// descending length, then ascending case-insensitive order
less :: proc(a, b: string) -> bool {
	if len(a) != len(b) {
		return len(a) > len(b)
	}
	return strings.compare(strings.to_lower(a, context.temp_allocator), strings.to_lower(b, context.temp_allocator)) < 0
}

main :: proc() {
	s := []string{"Here", "are", "some", "sample", "strings", "to", "be", "sorted"}
	slice.sort_by(s, less)
	fmt.println(strings.join(s, " ", context.temp_allocator))
}
