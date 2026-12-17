// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
package main

import "fmt"

type Func func(int) int
type FuncFunc func(Func) Func
type RecursiveFunc func(RecursiveFunc) Func

func main() {
	fac := Y(almost_fac)
	fib := Y(almost_fib)
	fmt.Print("Factorial(1..10)   : ")
	for i := 1; i <= 10; i++ {
		if i > 1 {
			fmt.Print("  ")
		}
		fmt.Print(fac(i))
	}
	fmt.Print("\nFibonacci(1..10)   : ")
	for i := 1; i <= 10; i++ {
		if i > 1 {
			fmt.Print("  ")
		}
		fmt.Print(fib(i))
	}
	fmt.Println()
}

func Y(f FuncFunc) Func {
	g := func(r RecursiveFunc) Func {
		return f(func(x int) int {
			return r(r)(x)
		})
	}
	return g(g)
}

func almost_fac(f Func) Func {
	return func(x int) int {
		if x <= 1 {
			return 1
		}
		return x * f(x-1)
	}
}

func almost_fib(f Func) Func {
	return func(x int) int {
		if x <= 2 {
			return 1
		}
		return f(x-1) + f(x-2)
	}
}
