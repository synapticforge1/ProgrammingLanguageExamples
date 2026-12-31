// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// An integer division by zero is undefined in Odin, so the quotient is tested instead (as main_v.v does).
package main

import "core:fmt"
import "core:math"

div_check :: proc(x, y: f64) {
	q := x / y
	if math.is_inf(q) || math.is_nan(q) {
		fmt.println("Attempt to divide by zero")
		return
	}
	fmt.printfln("%.1f", q)
}

main :: proc() {
	div_check(0, 40)
	div_check(40, 0)
}
