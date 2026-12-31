// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
package main

import (
	"fmt"
	"math"
	"strings"
)

func root(a float64, n int) float64 {
	n1 := n - 1
	n1f, rn := float64(n1), 1/float64(n)
	x, x0 := 1., 0.
	for {
		potx, t2 := 1/x, a
		for b := n1; b > 0; b >>= 1 {
			if b&1 == 1 {
				t2 *= potx
			}
			potx *= potx
		}
		x0, x = x, rn*(n1f*x+t2)
		if math.Abs(x-x0)*1e15 < x {
			break
		}
	}
	return x
}

func rootName(n int) string {
	switch n {
	case 1:
		return "identity"
	case 2:
		return "square root"
	case 3:
		return "cube root"
	}
	return fmt.Sprintf("%dth root", n)
}

func main() {
	inputs := []struct{ precision, n, x int }{{10, 5, 34}, {20, 10, 42}, {30, 2, 5}}
	fmt.Println("Nth Root:")
	fmt.Println(strings.Repeat("-", 50))
	for _, t := range inputs {
		desc := fmt.Sprintf("%s of %d at precision %d", rootName(t.n), t.x, t.precision)
		fmt.Printf("%-40s -> %.*f\n", desc, t.precision, root(float64(t.x), t.n))
	}
}
