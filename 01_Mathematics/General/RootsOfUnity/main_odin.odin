// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

// each value rounded to 14 significant digits (D74): scientific text with 13 digits after the point, read back;
// %v prints the shortest form, and a whole number gets ".0"
fmt14 :: proc(x: f64) -> string {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	s := fmt.tprintf("%v", v)
	if !strings.contains(s, ".") && !strings.contains(s, "e") {
		return fmt.tprintf("%s.0", s)
	}
	return s
}

main :: proc() {
	for n in 1 ..= 5 {
		fmt.print("[1")
		for k in 1 ..< n {
			a := f64(k * 2) * math.PI / f64(n)
			r := math.cos(a)
			i := math.sin(a)
			if abs(r) < 1e-6 {r = 0.0}
			if abs(i) < 1e-6 {i = 0.0}
			if i == 0.0 {
				fmt.printf(", %s", fmt14(r))
			} else if r == 0.0 {
				fmt.printf(", %si", fmt14(i))
			} else {
				fmt.printf(", %s + %si", fmt14(r), fmt14(i))
			}
		}
		fmt.println("]")
	}
}
