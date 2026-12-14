// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
)

func main() {
	// a slice has a runtime length; append grows its underlying array as needed.
	s := []int{}
	s = append(s, 1)
	s = append(s, 3)

	// assign a value to an element.  indexing is 0 based.
	s[0] = 2

	// retrieve element value with same syntax
	fmt.Println(s[0])
}
