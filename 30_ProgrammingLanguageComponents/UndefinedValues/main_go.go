// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Based on the Rosetta Code Go solution (GFDL 1.3) (nil marks an undefined value), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

// An empty interface holds nil until a value is stored in it.
var name interface{}

func check(which string) {
	if name == nil {
		fmt.Println("name is undefined at", which, "check")
	}
}

func main() {
	check("first")
	name = "Chocolate"
	check("second")
	name = nil
	check("third")
	name = 42
	check("fourth")
	fmt.Println("Done")
}
