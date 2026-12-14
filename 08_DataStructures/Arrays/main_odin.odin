// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	array: [dynamic]int
	defer delete(array)
	append(&array, 1)
	append(&array, 3)
	array[0] = 2
	fmt.println(array[0])
}
