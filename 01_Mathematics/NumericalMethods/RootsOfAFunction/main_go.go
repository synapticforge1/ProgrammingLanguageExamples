// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints what main_py.py prints: each step of the scan that hits a root or passes one. The secant refinement of the root is left out.
package main

import "fmt"

func main() {
	example := func(x float64) float64 { return x*x*x - 3*x*x + 2*x }
	findroots(example, -1, 3, .001)
}

func findroots(f func(float64) float64, lower, upper, step float64) {
	sign := f(lower) > 0
	for x := lower; x <= upper; x += step {
		value := f(x)
		status := ""
		switch {
		case value == 0:
			status = "at" // exact
		case (value > 0) != sign:
			status = "near" // approximate
		}
		if status != "" {
			fmt.Printf("Root found %s %e\n", status, x)
		}
		sign = value > 0
	}
}
