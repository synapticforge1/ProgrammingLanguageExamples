// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

horner :: proc(coeffs: []int, x: int) -> int {
	acc := 0
	#reverse for c in coeffs {
		acc = acc * x + c
	}
	return acc
}

main :: proc() {
	fmt.println(horner({-19, 7, -4, 6}, 3))
}
