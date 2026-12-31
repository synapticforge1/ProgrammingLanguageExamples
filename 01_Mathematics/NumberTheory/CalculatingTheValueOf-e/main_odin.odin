// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strconv"

// 14 significant digits (D74): scientific text with 13 digits after the point, read back; %v prints the shortest form
fmt14 :: proc(x: f64) -> string {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	return fmt.tprintf("%v", v)
}

main :: proc() {
	// Brother's formula
	e0 := 0.0
	e := 2.0
	n := 0
	fact := 1.0
	for e - e0 > 1e-15 {
		e0 = e
		n += 1
		fact *= f64(2 * n * (2 * n + 1))
		e += (2.0 * f64(n) + 2) / fact
	}
	fmt.printfln("Computed e = %s", fmt14(e))
	fmt.printfln("Real e = %s", fmt14(math.E))
}
