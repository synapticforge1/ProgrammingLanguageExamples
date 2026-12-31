// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strconv"

nsieve :: proc(n: int) {
	count := 0
	flags := make([]bool, n)
	defer delete(flags)
	for i in 2 ..< n {
		if !flags[i] {
			count += 1
			for j := i << 1; j < n; j += i {
				flags[j] = true
			}
		}
	}
	fmt.printf("Primes up to %8d %8d\n", n, count)
}

main :: proc() {
	n := 4
	if len(os.args) > 1 {
		n, _ = strconv.parse_int(os.args[1])
	}
	for i in 0 ..< 3 {
		nsieve(10000 << uint(n - i))
	}
}
