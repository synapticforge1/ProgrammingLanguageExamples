// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	a := 42
	assert(a == 42) // aborts the program when a is not 42, unless built with -disable-assert
	fmt.println("Assertion passed: the value is 42")
}
