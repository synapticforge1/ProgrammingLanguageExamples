// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

// The shared data mixes integers and strings, so the elements are interface values.
func uniq(list []any) []any {
	unique_set := make(map[any]int, len(list))
	i := 0
	for _, x := range list {
		if _, there := unique_set[x]; !there {
			unique_set[x] = i
			i++
		}
	}
	result := make([]any, len(unique_set))
	for x, i := range unique_set {
		result[i] = x
	}
	return result
}

func main() {
	items := []any{1, 2, 3, "a", "b", "c", 2, 3, 4, "b", "c", "d"}
	parts := []string{}
	for _, x := range uniq(items) {
		if s, ok := x.(string); ok {
			parts = append(parts, "'"+s+"'")
		} else {
			parts = append(parts, fmt.Sprint(x))
		}
	}
	fmt.Println("[" + strings.Join(parts, ", ") + "]")
}
