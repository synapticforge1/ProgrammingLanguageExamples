// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

show :: proc(v: $T) -> string {
	when T == string {
		return fmt.tprintf("'%s'", v)
	} else {
		return fmt.tprintf("%v", v)
	}
}

compare :: proc(a, b: $T) {
	fmt.println()
	if a < b do fmt.printfln("%s is strictly less than %s", show(a), show(b))
	if a <= b do fmt.printfln("%s is less than or equal to %s", show(a), show(b))
	if a > b do fmt.printfln("%s is strictly greater than %s", show(a), show(b))
	if a >= b do fmt.printfln("%s is greater than or equal to %s", show(a), show(b))
	if a == b do fmt.printfln("%s is equal to %s", show(a), show(b))
	if a != b do fmt.printfln("%s is not equal to %s", show(a), show(b))
}

main :: proc() {
	compare("YUP", "YUP")
	compare("BALL", "BELL")
	compare("24", "123")
	compare(24, 123)
	compare(5, 5)
}
