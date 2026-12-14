// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

type Triple struct{ gold, silver, bronze int }

func main() {
	// make an empty map
	olympicMedals := make(map[string]Triple)

	// set values
	olympicMedals["United States"] = Triple{1072, 859, 749}
	olympicMedals["Soviet Union"] = Triple{473, 376, 355}
	olympicMedals["Great Britain"] = Triple{246, 276, 284}
	olympicMedals["Germany"] = Triple{252, 260, 270}

	// Go randomises map iteration, so print in the insertion order.
	order := []string{"United States", "Soviet Union", "Great Britain", "Germany"}
	for _, country := range order {
		medals, ok := olympicMedals[country] // ok is true if the key exists
		if ok {
			fmt.Printf("%s: Triple(gold=%d, silver=%d, bronze=%d)\n", country, medals.gold, medals.silver, medals.bronze)
		}
	}
}
