// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

invsqr :: proc(n: f64) -> f64 {
	return 1 / (n * n)
}

main :: proc() {
	start, end := 1, 1000
	sum: f64 = 0.0
	for i := start; i <= end; i += 1 {
		sum += invsqr(f64(i))
	}
	fmt.printfln("%.14f", sum)
}
