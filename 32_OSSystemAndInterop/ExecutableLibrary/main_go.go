// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for the shared test data and the single-file form (D42). See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
package main

import (
	"fmt"
	"strings"
)

// ---- the library (RC's modulino.go) ----

// Function borrowed from Hailstone sequence task.
// 1st arg is the number to generate the sequence for.
// 2nd arg is a slice to recycle, to reduce garbage.
func hailstone(n int, recycle []int) []int {
	s := append(recycle[:0], n)
	for n > 1 {
		if n&1 == 0 {
			n = n / 2
		} else {
			n = 3*n + 1
		}
		s = append(s, n)
	}
	return s
}

func list(a []int) string {
	parts := make([]string, len(a))
	for i, v := range a {
		parts[i] = fmt.Sprint(v)
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

// The library's own demo (RC's libMain).
func libMain() {
	seq := hailstone(27, nil)
	fmt.Printf("hailstone(27) has %d elements, starts with %s and ends with %s.\n",
		len(seq), list(seq[0:4]), list(seq[len(seq)-4:]))

	var longest, length int
	for i := 1; i < 100000; i++ {
		if le := len(hailstone(i, nil)); le > length {
			longest = i
			length = le
		}
	}
	fmt.Printf("Maximum length %d was found for hailstone(%d) for numbers <100,000\n", length, longest)
}

// ---- the client (RC's hailstone.go) ----

func main() {
	libMain()

	const upto = 100000
	freq := make(map[int]int)
	for i := 1; i < upto; i++ {
		freq[len(hailstone(i, nil))]++
	}
	var mk, mv int
	for k, v := range freq {
		if v > mv {
			mk = k
			mv = v
		}
	}
	fmt.Printf("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<%d, is %d. It occurs %d times.\n", upto, mk, mv)
}
