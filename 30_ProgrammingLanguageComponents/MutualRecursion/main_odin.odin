// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

F :: proc(n: int) -> int {
	return 1 if n == 0 else n - M(F(n - 1))
}

M :: proc(n: int) -> int {
	return 0 if n == 0 else n - F(M(n - 1))
}

main :: proc() {
	fmt.print("[")
	for i in 0 ..< 20 {
		if i > 0 { fmt.print(", ") }
		fmt.print(F(i))
	}
	fmt.println("]")
	fmt.print("[")
	for i in 0 ..< 20 {
		if i > 0 { fmt.print(", ") }
		fmt.print(M(i))
	}
	fmt.println("]")
}
