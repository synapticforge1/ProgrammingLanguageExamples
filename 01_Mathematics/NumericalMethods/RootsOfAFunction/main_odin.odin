// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

f :: proc(x: f64) -> f64 {
	return x * x * x - 3.0 * x * x + 2.0 * x
}

main :: proc() {
	step := 1.0e-3
	x := -1.0
	s := f(x) > 0.0

	for x <= 3.0 {
		value := f(x)
		if value == 0.0 {
			fmt.printf("Root found at %.6e\n", x)
		} else if (value > 0.0) != s {
			fmt.printf("Root found near %.6e\n", x)
		}
		s = value > 0.0
		x += step
	}
}
