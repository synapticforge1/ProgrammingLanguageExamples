// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	x: [5]int = {1, 2, 3, 4, 5}
	y: [5]int = {6, 6, 6, 6, 6}

	xy: [len(x) + len(y)]int
	copy(xy[:], x[:])
	copy(xy[len(x):], y[:])

	fmt.println(x, "~", y, "=>", xy)
}
