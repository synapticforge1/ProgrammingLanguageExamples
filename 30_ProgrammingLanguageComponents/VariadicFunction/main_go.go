// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func printAll(things ...string) {
	// it's as if you declared "things" as a []string, containing all the arguments
	for _, x := range things {
		fmt.Println(x)
	}
}

func main() {
	printAll("Mary", "had", "a", "little", "lamb")
	args := []string{"Rosetta", "Code", "Is", "Awesome!"}
	printAll(args...)
}
