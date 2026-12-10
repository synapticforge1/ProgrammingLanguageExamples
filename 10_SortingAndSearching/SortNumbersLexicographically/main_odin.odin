// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"

lex_order :: proc(n: int) {
	first, last := 1, n
	if n < 1 {
		first, last = n, 1
	}
	strs := make([]string, last - first + 1)
	defer delete(strs)
	for i in first ..= last {
		strs[i - first] = fmt.aprintf("%d", i)
	}
	slice.sort_by(strs, proc(a, b: string) -> bool { return a < b })
	fmt.printf("%3d: [", n)
	for s, j in strs {
		if j > 0 {
			fmt.print(", ")
		}
		fmt.print(s)
		delete(s)
	}
	fmt.println("]")
}

main :: proc() {
	numbers := [5]int{0, 5, 13, 21, -22}
	fmt.println("In lexicographical order:\n")
	for n in numbers {
		lex_order(n)
	}
}
