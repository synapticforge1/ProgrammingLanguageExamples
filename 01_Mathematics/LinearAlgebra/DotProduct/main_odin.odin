// Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

dotp :: proc(a, b: []int) -> int {
	assert(len(a) == len(b), "Vector sizes must match")
	sum := 0
	for i in 0..<len(a) {
		sum += a[i] * b[i]
	}
	return sum
}

main :: proc() {
	a := []int{1, 3, -5}
	b := []int{4, -2, -1}
	fmt.println(dotp(a, b))
}
