// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

less :: proc(a, b: []int) -> bool {
	l := min(len(a), len(b))
	for i in 0 ..< l {
		if a[i] != b[i] {
			return a[i] < b[i]
		}
	}
	return l < len(b)
}

main :: proc() {
	lists := [][]int{
		{1, 2, 3, 4, 5},
		{1, 2, 1, 5, 2, 2},
		{1, 2, 1, 5, 2},
		{1, 2, 1, 5, 2},
		{1, 2, 1, 3, 2},
		{1, 2, 0, 4, 4, 0, 0, 0},
		{1, 2, 0, 4, 4, 1, 0, 0},
	}
	for l, i in lists {
		fmt.printf("list%d : [", i + 1)
		for v, j in l {
			if j > 0 {
				fmt.printf(", ")
			}
			fmt.printf("%d", v)
		}
		fmt.println("]")
	}
	fmt.println()
	for i in 0 ..< len(lists) - 1 {
		fmt.printfln("list%d > list%d = %s", i + 1, i + 2, "True" if less(lists[i + 1], lists[i]) else "False")
	}
}
