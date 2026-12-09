// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func main() {
	x := 42
	if x != 42 {
		panic(42)
	}
	fmt.Println("Assertion passed: the value is 42")
}
