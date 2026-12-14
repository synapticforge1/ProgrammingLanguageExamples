// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

func show(v []int) string {
	return "[" + strings.ReplaceAll(strings.Trim(fmt.Sprint(v), "[]"), " ", ", ") + "]"
}

func main() {
	// Idiomatic in Go is use of the append function.
	a := []int{1, 2, 3, 4, 5}
	b := []int{6, 6, 6, 6, 6} // these are technically slices, not arrays
	c := append(append([]int{}, a...), b...)
	fmt.Println(show(a), "~", show(b), "=>", show(c))
}
