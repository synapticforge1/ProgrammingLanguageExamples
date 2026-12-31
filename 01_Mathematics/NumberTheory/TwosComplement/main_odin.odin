// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	values := [?]i32{0, 1, -1, 42, -42, 2147483647, min(i32)}
	for n in values {
		b := u32(n)
		plus_one := ~b + 1
		fmt.printfln("n=%d bits=%032b flipped=%032b plus_one=%032b result=%d", n, b, ~b, plus_one, i32(plus_one))
	}
}
