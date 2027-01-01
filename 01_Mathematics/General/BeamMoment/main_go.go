// Original example from this collection (not a Rosetta Code task): Beam moment
// Existing Go version from this collection (written before the 18-language conversion).
// Changed (D93): prints four beams with 6 decimals; it printed the first one in the language's default format.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
package main

import "fmt"

func mom(w float64, l float64) float64 {
	return w * l * l / 8.0
}

func main() {
	for _, b := range [][2]float64{{100.0, 10.0}, {20.0, 6.0}, {12.5, 4.0}, {1.5, 0.5}} {
		fmt.Printf("w = %f, l = %f: moment = %f\n", b[0], b[1], mom(b[0], b[1]))
	}
}
