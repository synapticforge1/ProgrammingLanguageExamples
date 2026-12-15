// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:mem"

main :: proc() {
	ptr, _ := mem.alloc(10 * size_of(i32)) // Allocate heap memory
	ints := ([^]i32)(ptr)
	sum: i32 = 0
	for i in 0 ..< 10 {
		ints[i] = i32(i * i)
		sum += ints[i]
	}
	fmt.printf("heap: 10 ints filled with i*i, sum = %d\n", sum)

	ptr2, _ := mem.resize(ptr, 10 * size_of(i32), 11 * size_of(i32))
	ints = ([^]i32)(ptr2)
	ints[10] = 100
	sum = 0
	for i in 0 ..< 11 {
		sum += ints[i]
	}
	fmt.printf("heap: grown to 11 ints, last = %d, sum = %d\n", ints[10], sum)

	zptr, _ := mem.alloc(10 * size_of(i32)) // alloc zeroes by default
	z := ([^]i32)(zptr)
	sum = 0
	for i in 0 ..< 10 {
		sum += z[i]
	}
	fmt.printf("heap: zeroed 10 ints, sum = %d\n", sum)

	onstack: [10]i32 // stack
	sum = 0
	for i in 0 ..< 10 {
		onstack[i] = i32(i * 3)
		sum += onstack[i]
	}
	fmt.printf("stack: 10 ints filled with i*3, sum = %d\n", sum)

	mem.free(ptr2)
	mem.free(zptr)
	fmt.println("released")
}
