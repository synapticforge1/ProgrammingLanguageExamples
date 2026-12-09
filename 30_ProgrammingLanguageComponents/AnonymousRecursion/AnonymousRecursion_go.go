package main

import (
	"fmt"
)

func fib(n int) *int {
	var actualFib func(n int) int
	actualFib = func(n int) int {
		if n < 2 {
			return n
		}
		return actualFib(n-1) + actualFib(n-2)
	}

	if n < 0 {
		return nil
	}
	result := actualFib(n)
	return &result
}

func main() {
	fmt.Printf("Fib(-1) = %d\n", fib(-1))
	fmt.Printf("Fib(0) = %d\n", fib(0))
	fmt.Printf("Fib(1) = %d\n", fib(1))
	fmt.Printf("Fib(2) = %d\n", fib(2))
	fmt.Printf("Fib(3) = %d\n", fib(3))
	fmt.Printf("Fib(4) = %d\n", fib(4))
	fmt.Printf("Fib(5) = %d\n", fib(5))
	fmt.Printf("Fib(10) = %d\n", fib(10))
}
