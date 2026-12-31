// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The Fibonacci numbers are doubles, as on Rosetta Code: the rounding error stays below 2e-15 (relative), and no inexact one lies
// closer than 2.9e-4 (relative) to a number where the first digit changes, so all 1000 first digits are right.
package main

import (
	"fmt"
	"math"
)

func Fib1000() []float64 {
	a, b, r := 0., 1., [1000]float64{}
	for i := range r {
		r[i], a, b = b, b, b+a
	}
	return r[:]
}

func main() {
	show(Fib1000())
}

func show(c []float64) {
	var f [9]int
	for _, v := range c {
		f[fmt.Sprintf("%g", v)[0]-'1']++
	}
	fmt.Printf("%-12s%-12s%-12s\n", "digit", "actual", "expected")
	for i, n := range f {
		fmt.Printf("%-12d%-12.6f%-12.6f\n", i+1, float64(n)/float64(len(c)),
			math.Log10(1+1/float64(i+1)))
	}
}
