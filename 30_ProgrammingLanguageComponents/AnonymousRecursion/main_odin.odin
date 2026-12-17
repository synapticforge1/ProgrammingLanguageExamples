// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md. Odin procedures nest, but a nested one cannot capture locals; the helper is declared inside fib so it pollutes no namespace.
package main

import "core:fmt"

fib :: proc(n: int) -> (result: int, ok: bool) {
	actual_fib :: proc(n: int) -> int {
		if n < 2 {
			return n
		}
		return actual_fib(n - 1) + actual_fib(n - 2)
	}

	if n < 0 {
		return 0, false
	}
	return actual_fib(n), true
}

main :: proc() {
	ns := [?]int{-1, 0, 1, 2, 3, 4, 5, 10}
	for n in ns {
		if r, ok := fib(n); ok {
			fmt.printfln("Fib(%d) = %d", n, r)
		} else {
			fmt.printfln("Fib(%d) = None", n)
		}
	}
}
