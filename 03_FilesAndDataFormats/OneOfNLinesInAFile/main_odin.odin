// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

// Park-Miller "minstd" generator, the same in every language: state starts at 1.
state: u64 = 1

randrange :: proc(n: int) -> int {
	state = state * 48271 % 2147483647
	return int(state % u64(n))
}

one_of_n :: proc(n: int) -> int {
	choice := 1
	for i in 2 ..= n {
		if randrange(i) == 0 {
			choice = i
		}
	}
	return choice
}

main :: proc() {
	freq: [10]int
	for _ in 0 ..< 1000000 {
		freq[one_of_n(10) - 1] += 1
	}
	fmt.print("[")
	for v, i in freq {
		if i > 0 {
			fmt.print(", ")
		}
		fmt.print(v)
	}
	fmt.println("]")
}
