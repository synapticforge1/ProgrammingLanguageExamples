// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
package main

import "core:fmt"
import "core:math"
import "core:strings"

nth_root :: proc(precision: int, n, x: f64) -> f64 {
	a := x / n
	threshold := 1 / math.pow(10, f64(precision))
	for {
		// Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
		b := (1 / n) * ((n - 1) * a + x / math.pow(a, n - 1))
		if abs(a - b) < threshold {return b}
		a = b
	}
}

root_name :: proc(n: int) -> string {
	switch n {
	case 1:
		return "identity"
	case 2:
		return "square root"
	case 3:
		return "cube root"
	}
	return fmt.tprintf("%dth root", n)
}

print_nth_root_table :: proc(header: string, inputs: [][3]int) {
	fmt.println(header)
	fmt.println(strings.repeat("-", 50, context.temp_allocator))
	for t in inputs {
		precision, n, x := t[0], t[1], t[2]
		desc := fmt.tprintf("%s of %d at precision %d", root_name(n), x, precision)
		fmt.printf("%-40s -> %.*f\n", desc, precision, nth_root(precision, f64(n), f64(x)))
	}
}

main :: proc() {
	print_nth_root_table("Nth Root:", {{10, 5, 34}, {20, 10, 42}, {30, 2, 5}})
}
