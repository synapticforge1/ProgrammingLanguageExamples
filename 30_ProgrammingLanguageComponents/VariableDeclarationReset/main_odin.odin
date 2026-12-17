// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	s := []int{1, 2, 2, 3, 4, 4, 5}

	// There is no output as 'prev' is created anew each time
	// around the loop and set implicitly to zero.
	for i := 0; i < len(s); i += 1 {
		curr := s[i]
		prev: int
		if i > 0 && curr == prev {
			fmt.println(i)
		}
		prev = curr
	}

	// Now 'prev' is created only once and reassigned
	// each time around the loop producing the desired output.
	prev: int
	for i := 0; i < len(s); i += 1 {
		curr := s[i]
		if i > 0 && curr == prev {
			fmt.println(i)
		}
		prev = curr
	}
}
