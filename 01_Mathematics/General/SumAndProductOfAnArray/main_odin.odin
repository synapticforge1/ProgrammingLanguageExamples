// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	sum, prod := 0, 1
	for x in ([?]int{1, 2, 3, 4}) {
		sum += x
		prod *= x
	}
	fmt.println(sum)
	fmt.println(prod)
}
