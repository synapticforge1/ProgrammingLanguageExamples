// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"sort"
	"strings"
)

func main() {
	// givens
	values := []int{7, 6, 5, 4, 3, 2, 1, 0}
	indices := map[int]int{6: 0, 1: 0, 7: 0}

	orderedValues := make([]int, len(indices))
	orderedIndices := make([]int, len(indices))
	i := 0
	for j := range indices {
		// validate that indices are within list boundaries
		if j < 0 || j >= len(values) {
			fmt.Println("Invalid index: ", j)
			return
		}
		// extract elements to sort
		orderedValues[i] = values[j]
		orderedIndices[i] = j
		i++
	}
	// sort
	sort.Ints(orderedValues)
	sort.Ints(orderedIndices)

	// replace sorted values
	for i, v := range orderedValues {
		values[orderedIndices[i]] = v
	}
	parts := make([]string, len(values))
	for i, v := range values {
		parts[i] = fmt.Sprint(v)
	}
	fmt.Println("[" + strings.Join(parts, ", ") + "]")
}
