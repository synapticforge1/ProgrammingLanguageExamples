// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// math.round() sends a half away from zero: 2.5 gives 3, -2.5 gives -3.
import math

fn sciround(value f64, sigfigs int) f64 {
	if value == 0 {
		return 0
	}
	sign := if value < 0 { -1.0 } else { 1.0 }
	abs_value := math.abs(value)
	exponent := int(math.floor(math.log10(abs_value) + 1))
	sigfigp1 := i64(math.trunc(abs_value * math.pow(10, sigfigs - exponent + 1))) - i64(math.trunc(abs_value * math.pow(10,
		sigfigs - exponent))) * 10
	sigfig := i64(math.trunc(abs_value * math.pow(10, sigfigs - exponent))) - i64(math.trunc(abs_value * math.pow(10,
		sigfigs - exponent - 1))) * 10
	wholenumber := if sigfigp1 == 5 && sigfig % 2 == 0 {
		math.floor(abs_value * math.pow(10, sigfigs - exponent))
	} else {
		math.round(abs_value * math.pow(10, sigfigs - exponent))
	}
	return sign * wholenumber / math.pow(10, sigfigs - exponent)
}

fn main() {
	digt := 10
	numerators := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 56998, 56999, 57000,
		57001, 57002, 57003, 57004, 57005, 57006]
	for num in numerators {
		println(sciround(f64(num) / 9.0, digt))
		if num <= 18 {
			println(sciround(f64(num) / 7.0, digt))
		}
	}
}
