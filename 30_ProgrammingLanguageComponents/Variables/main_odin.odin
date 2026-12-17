// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin is statically typed: example1 cannot refer to a string later, so a second variable holds "goodbye".
package main

import "core:fmt"

main :: proc() {
	example1: int = 3
	example2: f64 = 3.0
	example3: bool = true
	example4: string = "hello"
	fmt.printf("%d %.1f %s %s\n", example1, example2, example3 ? "True" : "False", example4)

	example1_text: string = "goodbye"
	fmt.printf("%s %.1f %s %s\n", example1_text, example2, example3 ? "True" : "False", example4)
}
