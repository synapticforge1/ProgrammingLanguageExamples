// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Transliterated from main_ts.ts (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

to_fraction :: proc(x: f64) -> string {
	tolerance := 0.0
	h1 := 1.0
	h2 := 0.0
	k1 := 0.0
	k2 := 1.0
	b := x
	for {
		a := math.floor(b)
		aux := h1
		h1 = a * h1 + h2
		h2 = aux
		aux = k1
		k1 = a * k1 + k2
		k2 = aux
		b = 1 / (b - a)
		if !(abs(x - h1 / k1) > x * tolerance) {break}
	}
	return fmt.tprintf("%d/%d", i64(math.round(h1)), i64(math.round(k1)))
}

main :: proc() {
	floats := [3]f64{0.9054054, 0.518518, 0.75}
	for d in floats {
		fmt.println(d, to_fraction(d))
	}
	strs := strings.split("0.9054054 0.518518 0.75", " ")
	for s in strs {
		v, _ := strconv.parse_f64(s)
		fmt.println(s, to_fraction(v))
	}
}
