// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Go is garbage collected: make allocates, and releasing is dropping the last reference.
package main

import "fmt"

func sum(a []int) int {
	s := 0
	for _, x := range a {
		s += x
	}
	return s
}

func main() {
	ints := make([]int, 10) // heap (the compiler decides by escape analysis)
	for i := range ints {
		ints[i] = i * i
	}
	fmt.Printf("heap: 10 ints filled with i*i, sum = %d\n", sum(ints))

	ints = append(ints, 100) // grows into a new backing array
	fmt.Printf("heap: grown to %d ints, last = %d, sum = %d\n", len(ints), ints[10], sum(ints))

	zeroed := make([]int, 10) // zeroed by make
	fmt.Printf("heap: zeroed 10 ints, sum = %d\n", sum(zeroed))

	var onstack [10]int // array value: stack allocated
	for i := range onstack {
		onstack[i] = i * 3
	}
	fmt.Printf("stack: 10 ints filled with i*3, sum = %d\n", sum(onstack[:]))

	ints, zeroed = nil, nil // drop the references; the collector reclaims the memory
	fmt.Println("released")
}
