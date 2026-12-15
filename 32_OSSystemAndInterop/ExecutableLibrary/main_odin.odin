// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
package main

import "core:fmt"

// ---- the library ----
// Fills seq (recycled, like the Go version) with the hailstone sequence of start.
hailstone :: proc(start: int, seq: ^[dynamic]int) {
	clear(seq)
	n := start
	append(seq, n)
	for n > 1 {
		if n & 1 == 1 {
			n = 3 * n + 1
		} else {
			n /= 2
		}
		append(seq, n)
	}
}

// The library's own demo.
library_main :: proc() {
	seq: [dynamic]int
	defer delete(seq)
	hailstone(27, &seq)
	fmt.printfln("hailstone(27) has %d elements, starts with %v and ends with %v.", len(seq), seq[:4], seq[len(seq) - 4:])

	max_len, max_n := 0, 0
	for i in 1 ..< 100000 {
		hailstone(i, &seq)
		if len(seq) > max_len {
			max_len = len(seq)
			max_n = i
		}
	}
	fmt.printfln("Maximum length %d was found for hailstone(%d) for numbers <100,000", max_len, max_n)
}

// ---- the client ----
main :: proc() {
	library_main()

	upto :: 100000
	seq: [dynamic]int
	defer delete(seq)
	freq: [1000]int
	for n in 1 ..< upto {
		hailstone(n, &seq)
		freq[len(seq)] += 1
	}
	best_len, best := 0, 0
	for c, k in freq {
		if c > best {
			best = c
			best_len = k
		}
	}
	fmt.printfln("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<%d, is %d. It occurs %d times.", upto, best_len, best)
}
