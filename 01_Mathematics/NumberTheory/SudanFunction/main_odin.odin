// Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

F :: proc(n, x, y: int) -> int {
	if n == 0 {
		return x + y
	} else if y == 0 {
		return x
	}
	return F(n - 1, F(n, x, y - 1), F(n, x, y - 1) + y)
}

main :: proc() {
	fmt.printfln("F(1,3,3) =  %d", F(1, 3, 3))
}
