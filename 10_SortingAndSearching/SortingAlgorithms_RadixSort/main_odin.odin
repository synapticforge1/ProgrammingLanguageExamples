// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

// sort unsigned ints by binary MSD radix partitioning
rad_sort_u :: proc(a: []u32, bit: u32) {
	bit := bit
	if bit == 0 || len(a) < 2 do return
	ll, rr := 0, len(a) - 1
	for {
		for ll < rr && (a[ll] & bit) == 0 do ll += 1
		for ll < rr && (a[rr] & bit) != 0 do rr -= 1
		if ll >= rr do break
		a[ll], a[rr] = a[rr], a[ll]
	}
	if (bit & a[ll]) == 0 && ll < len(a) do ll += 1
	bit >>= 1
	rad_sort_u(a[:ll], bit)
	rad_sort_u(a[ll:], bit)
}

// sort signed ints: flip highest bit, sort as unsigned, flip back
radix_sort :: proc(a: []i32) {
	x := transmute([]u32)a
	for &v in x do v ~= 0x80000000
	rad_sort_u(x, 0x80000000)
	for &v in x do v ~= 0x80000000
}

show :: proc(a: []i32) {
	for v, i in a {
		if i > 0 do fmt.print(" ")
		fmt.print(v)
	}
	fmt.println()
}

main :: proc() {
	x := [10]i32{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	show(x[:])
	radix_sort(x[:])
	show(x[:])
}
