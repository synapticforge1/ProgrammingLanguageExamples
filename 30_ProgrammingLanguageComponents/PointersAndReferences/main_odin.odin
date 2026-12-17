// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Cell :: struct {
	value: int,
}

foo :: proc(s: string) {
	fmt.println(s)
}

main :: proc() {
	d := new(Cell)
	d.value = 10
	fmt.println(d.value)
	free(d)

	b := [?]proc(s: string){foo} // a procedure value in an array
	b[0]("foo")

	v := 3
	pointer := &v
	fmt.printfln("var = %d, *pointer = %d", v, pointer^)
	pointer^ = 42
	fmt.printfln("after *pointer = 42: var = %d", v)
	other := 7
	pointer = &other
	fmt.printfln("pointer rebound to other: *pointer = %d", pointer^)

	array := [4]int{1, 2, 3, 7}
	p := raw_data(array[:]) // a multi-pointer: indexable from the start
	fmt.printfln("element 4 through an array pointer: %d", p[3])

	x := Cell{0}
	alias := &x
	x.value = 5
	fmt.printfln("alias of an object sees the change: %d", alias.value)

	arr := []int{1, 2, 3}
	same := arr // a slice is a pointer and a length
	arr[0] = 99
	copied := make([]int, len(arr))
	copy(copied, arr)
	arr[1] = 77
	fmt.printfln("arr = %d %d %d, alias = %d %d %d, copy = %d %d %d", arr[0], arr[1], arr[2],
		same[0], same[1], same[2], copied[0], copied[1], copied[2])

	pointer = nil
	fmt.printfln("pointer is null: %v", pointer == nil)
}
