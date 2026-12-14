// Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func main() {
	arr := [...]string{"foo", "bar", "baz", "biff"}

	fmt.Printf("the array has %v elements\n", len(arr))
}
