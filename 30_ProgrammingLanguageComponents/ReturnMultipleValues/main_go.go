// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func addsub(x, y int) (sum, difference int) {
	sum = x + y
	difference = x - y
	return
}

func main() {
	sum, difference := addsub(33, 12)
	fmt.Printf("33 + 12 = %d\n", sum)
	fmt.Printf("33 - 12 = %d\n", difference)
}
