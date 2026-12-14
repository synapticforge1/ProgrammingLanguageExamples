// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

type point struct {
	x, y float64
}

func main() {
	p := point{x: 1.0, y: 2.5}
	fmt.Printf("x=%.1f, y=%.1f\n", p.x, p.y)
}
