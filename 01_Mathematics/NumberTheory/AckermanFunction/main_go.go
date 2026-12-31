// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func Ackermann(m, n uint) uint {
	switch uint(0) {
	case m:
		return n + 1
	case n:
		return Ackermann(m-1, 1)
	}
	return Ackermann(m-1, Ackermann(m, n-1))
}

func main() {
	for m := uint(0); m <= 4; m++ {
		for n := uint(0); n < 5-m; n++ {
			fmt.Printf("A(%d, %d) = %d\n", m, n, Ackermann(m, n))
		}
	}
}
