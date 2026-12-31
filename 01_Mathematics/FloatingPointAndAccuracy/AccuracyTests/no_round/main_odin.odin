// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
package main

import "core:fmt"

show :: proc(first, last: int) {
	// Note (Odin): constants are worked out more exactly than f64, so f64(0.1 + 0.2) prints 0.3. The division here uses
	// f64 variables.
	divisor: f64 = 9.0
	for n in first ..= last {
		fmt.println(f64(n) / divisor)
	}
}

main :: proc() {
	show(1, 18)
	show(56998, 57006)
}
