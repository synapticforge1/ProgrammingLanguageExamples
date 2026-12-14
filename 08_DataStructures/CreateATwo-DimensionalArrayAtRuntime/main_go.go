// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

func main() {
	row, col := 4, 5 // fixed instead of read with fmt.Scan

	// allocate composed 2d array
	a := make([][]int, row)
	for i := range a {
		a[i] = make([]int, col)
	}

	// assign
	for i := range a {
		for j := range a[i] {
			a[i][j] = 1 + i + j
		}
	}

	// retrieve
	for _, r := range a {
		parts := make([]string, len(r))
		for j, v := range r {
			parts[j] = fmt.Sprint(v)
		}
		fmt.Printf("[ %s ]\n", strings.Join(parts, ", "))
	}

	// remove only reference
	a = nil
	// memory allocated earlier with make can now be garbage collected.
}
