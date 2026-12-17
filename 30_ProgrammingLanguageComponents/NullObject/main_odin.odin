// Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	x: ^int = nil
	if x == nil {
		fmt.println("x is None")
	} else {
		fmt.println("x is not None")
	}
}
