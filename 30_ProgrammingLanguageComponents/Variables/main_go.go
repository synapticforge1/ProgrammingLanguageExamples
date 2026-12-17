// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func show(example1 any, example2 float64, example3 bool, example4 string) {
	b := "False"
	if example3 {
		b = "True"
	}
	fmt.Printf("%v %.1f %s %s\n", example1, example2, b, example4)
}

func main() {
	var example1 any // declaration (RC: var x int)
	example1 = 3     // assignment (RC: x = 3)
	example2 := 3.0  // short declaration (RC: x := 3)
	example3 := true
	example4 := "hello"
	show(example1, example2, example3, example4)

	example1 = "goodbye" // an any variable can hold a value of another type
	show(example1, example2, example3, example4)
}
