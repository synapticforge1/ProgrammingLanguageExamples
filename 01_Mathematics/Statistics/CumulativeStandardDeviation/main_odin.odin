// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A procedure that takes one number at a time and keeps its state in a struct.
package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

SD :: struct {
	sum:  f64,
	sum2: f64,
	n:    f64,
}

calculate :: proc(sd: ^SD, x: f64) -> f64 {
	sd.sum += x
	sd.sum2 += x * x
	sd.n += 1.0
	return math.sqrt(sd.sum2 / sd.n - (sd.sum * sd.sum) / (sd.n * sd.n))
}

// 14 significant digits (D74): scientific text with 13 digits after the point, read back; %v prints the shortest form, and a
// whole number gets ".0", like Python's repr
fmt14 :: proc(x: f64) -> string {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	s := fmt.tprintf("%v", v)
	if !strings.contains(s, ".") && !strings.contains(s, "e") {
		return fmt.tprintf("%s.0", s)
	}
	return s
}

main :: proc() {
	sd: SD
	for value in ([]int{2, 4, 4, 4, 5, 5, 7, 9}) {
		result := calculate(&sd, f64(value))
		fmt.printfln("%d, %s", value, fmt14(result))
	}
}
