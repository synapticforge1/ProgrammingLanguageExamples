// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
)

// function called for by task
func posInf() float64 {
	return math.Inf(1) // argument specifies positive infinity
}

func show(x float64) {
	fmt.Println(math.IsInf(x, 0))
	fmt.Println(!math.IsInf(x, 0) && !math.IsNaN(x))
	fmt.Println(x < 0, x > 0)
}

func main() {
	x := 1.5 // type of x determined by literal
	// that this compiles demonstrates that posInf returns same type as x,
	// the type specified by the task.
	x = posInf()
	show(x)  // +∞
	show(-x) // -∞
}
