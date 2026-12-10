// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

qselect :: proc(v: []int, k: int) -> int {
	length := len(v)
	st := 0
	for i in 0 ..< length - 1 {
		if v[i] > v[length - 1] do continue
		v[i], v[st] = v[st], v[i]
		st += 1
	}
	v[length - 1], v[st] = v[st], v[length - 1]

	if k == st do return v[st]
	if st > k do return qselect(v[:st], k)
	return qselect(v[st:], k - st)
}

main :: proc() {
	x := [10]int{9, 8, 7, 6, 5, 0, 1, 2, 3, 4}
	y: [10]int

	fmt.print("[")
	for i in 0 ..< 10 {
		y = x // qselect modifies the array
		if i > 0 do fmt.print(", ")
		fmt.print(qselect(y[:], i))
	}
	fmt.println("]")
}
