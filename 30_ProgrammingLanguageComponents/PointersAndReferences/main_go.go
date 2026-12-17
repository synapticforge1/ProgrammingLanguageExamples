// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

type Cell struct{ value int }

func foo(s string) { fmt.Println(s) }

func three() *int {
	i := 3
	return &i // valid.  no worry, no crash.
}

func main() {
	d := &Cell{10} // allocates a Cell and returns a pointer to it
	fmt.Println(d.value)

	b := []func(string){foo} // a function value in a slice
	b[0]("foo")

	pointer := three()
	fmt.Printf("var = %d, *pointer = %d\n", *pointer, *pointer)
	*pointer = 42
	fmt.Printf("after *pointer = 42: var = %d\n", *pointer)
	other := 7
	pointer = &other
	fmt.Printf("pointer rebound to other: *pointer = %d\n", *pointer)

	array := []int{1, 2, 3, 7}
	tail := array[3:] // a slice is a pointer, a length and a capacity
	fmt.Printf("element 4 through an array pointer: %d\n", tail[0])

	x := &Cell{0}
	alias := x
	x.value = 5
	fmt.Printf("alias of an object sees the change: %d\n", alias.value)

	arr := []int{1, 2, 3}
	same := arr
	arr[0] = 99
	copied := make([]int, len(arr))
	copy(copied, arr)
	arr[1] = 77
	fmt.Printf("arr = %d %d %d, alias = %d %d %d, copy = %d %d %d\n", arr[0], arr[1], arr[2],
		same[0], same[1], same[2], copied[0], copied[1], copied[2])

	pointer = nil
	fmt.Printf("pointer is null: %t\n", pointer == nil)
}
