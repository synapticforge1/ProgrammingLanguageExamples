// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

ackermann :: proc(m, n: uint) -> uint {
	if m == 0 {
		return n + 1
	}
	if n == 0 {
		return ackermann(m - 1, 1)
	}
	return ackermann(m - 1, ackermann(m, n - 1))
}

main :: proc() {
	for m: uint = 0; m <= 4; m += 1 {
		for n: uint = 0; n < 5 - m; n += 1 {
			fmt.printfln("A(%d, %d) = %d", m, n, ackermann(m, n))
		}
	}
}
