// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"errors"
	"fmt"
)

func fib(n int) (result int, err error) {
	var fib func(int) int // Must be declared first so it can be called in the closure
	fib = func(n int) int {
		if n < 2 {
			return n
		}
		return fib(n-1) + fib(n-2)
	}

	if n < 0 {
		err = errors.New("negative n is forbidden")
		return
	}

	result = fib(n)
	return
}

func main() {
	for _, n := range []int{-1, 0, 1, 2, 3, 4, 5, 10} {
		if result, err := fib(n); err != nil {
			fmt.Printf("Fib(%d) = None\n", n)
		} else {
			fmt.Printf("Fib(%d) = %d\n", n, result)
		}
	}
}
