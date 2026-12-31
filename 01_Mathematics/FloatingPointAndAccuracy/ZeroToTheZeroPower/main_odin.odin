// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0.
// A float or int base uses math.pow; a Decimal base returns not-ok on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
package main

import "core:fmt"
import "core:math"

decimal_pow :: proc(base: f64, exponent: int) -> (string, bool) {
	if base == 0.0 && exponent == 0 {
		return "", false
	}
	return "0", true
}

main :: proc() {
	label := [6]string{"0", "0.0", "0", "0", "-0.0", "-0.0"}
	decimal := [6]bool{false, false, true, false, false, true}
	neg_zero := math.copy_sign(f64(0), f64(-1))
	value := [6]f64{0.0, 0.0, 0.0, 0.0, neg_zero, neg_zero}
	for i in 0 ..< 6 {
		for j in 0 ..< 6 {
			ans: string
			if decimal[i] {
				r, ok := decimal_pow(value[i], int(value[j]))
				ans = ok ? r : "<Exception raised>"
			} else {
				ans = fmt.tprintf("%.1f", math.pow(value[i], value[j]))
			}
			fmt.printf("%5s ** %-5s =   %s\n", label[i], label[j], ans)
		}
	}
}
