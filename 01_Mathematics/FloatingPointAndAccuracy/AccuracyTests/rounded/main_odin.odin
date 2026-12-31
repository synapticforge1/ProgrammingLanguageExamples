// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// math.round() sends a half away from zero: 2.5 gives 3, -2.5 gives -3.
package main

import "core:fmt"
import "core:math"

sciround :: proc(value: f64, sigfigs: int) -> f64 {
	if value == 0 {
		return 0
	}
	sign: f64 = -1 if value < 0 else 1
	abs_value := abs(value)
	exponent := int(math.floor(math.log10(abs_value) + 1))
	pow10 :: proc(n: int) -> f64 {
		return math.pow(f64(10), f64(n))
	}
	sigfigp1 := i64(math.trunc(abs_value * pow10(sigfigs - exponent + 1))) - i64(math.trunc(abs_value * pow10(sigfigs - exponent))) * 10
	sigfig := i64(math.trunc(abs_value * pow10(sigfigs - exponent))) - i64(math.trunc(abs_value * pow10(sigfigs - exponent - 1))) * 10
	wholenumber: f64
	if sigfigp1 == 5 && sigfig % 2 == 0 {
		wholenumber = math.floor(abs_value * pow10(sigfigs - exponent))
	} else {
		wholenumber = math.round(abs_value * pow10(sigfigs - exponent))
	}
	return sign * wholenumber / pow10(sigfigs - exponent)
}

main :: proc() {
	digt := 10
	numerators := [?]f64 {
		1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
		56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006,
	}
	for num in numerators {
		fmt.println(sciround(num / 9.0, digt))
		if num <= 18 {
			fmt.println(sciround(num / 7.0, digt))
		}
	}
}
