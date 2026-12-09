package main

import (
	"fmt"
	"math"
)

func main() {
	e0 := 0.0
	e := 2.0
	n := 0
	fact := 1.0
	for e-e0 > 1e-15 {
		e0 = e
		n += 1
		fact *= float64(2 * n * (2*n + 1))
		e += (2.0*float64(n) + 2) / fact
	}
	fmt.Printf("Computed e = %v\n", e)
	fmt.Printf("Real e = %v\n", math.E)
	fmt.Printf("Error = %v\n", math.E-e)
	fmt.Printf("Number of iterations = %v\n", n)
}
