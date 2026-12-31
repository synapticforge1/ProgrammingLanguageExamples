// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func main() {
	fmt.Print("Fibonacci digit multipliers: [")
	printMultipliers(1, 1, 20)
	fmt.Println("]")
	for i := 0; i <= 20; i++ {
		fmt.Printf("%3d: %8b\n", i, zeckendorf(i))
	}
}

// printMultipliers prints the sequence {1, 2, 3,..} from its first member >= n
// down to 1: construct sequence on the way in, print it on the way out.
func printMultipliers(fib0, fib1, n int) {
	if fib1 < n {
		printMultipliers(fib1, fib0+fib1, n)
		fmt.Print(", ")
	}
	fmt.Print(fib1)
}

func zeckendorf(n int) int {
	// initial arguments of fib0 = 1 and fib1 = 1 will produce
	// the Fibonacci sequence {1, 2, 3,..} on the stack as successive
	// values of fib1.
	_, set := zr(1, 1, n, 0)
	return set
}

func zr(fib0, fib1, n int, bit uint) (remaining, set int) {
	if fib1 > n {
		return n, 0
	}
	// recurse.
	// construct sequence on the way in, construct ZR on the way out.
	remaining, set = zr(fib1, fib0+fib1, n, bit+1)
	if fib1 <= remaining {
		set |= 1 << bit
		remaining -= fib1
	}
	return
}
