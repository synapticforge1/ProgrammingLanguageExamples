// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strconv"

// each value rounded to 14 significant digits (D74): scientific text with 13 digits after the point, read back; %v prints the shortest form
r14 :: proc(x: f64) -> f64 {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	return v
}

main :: proc() {
	pi := 4 * math.atan(f64(1))
	// Pi / 4 is 45 degrees. All answers should be the same.
	radians := pi / 4
	degrees := 45.0
	fmt.printfln("Sine: %v %v", r14(math.sin_f64(radians)), r14(math.sin_f64(degrees * pi / 180)))
	fmt.printfln("Cosine: %v %v", r14(math.cos_f64(radians)), r14(math.cos_f64(degrees * pi / 180)))
	fmt.printfln("Tangent: %v %v", r14(math.tan_f64(radians)), r14(math.tan_f64(degrees * pi / 180)))
	temp := math.asin_f64(math.sin_f64(radians))
	fmt.printfln("Arcsine: %v %v", r14(temp), r14(temp * 180 / pi))
	temp = math.acos_f64(math.cos_f64(radians))
	fmt.printfln("Arccosine: %v %v", r14(temp), r14(temp * 180 / pi))
	temp = math.atan(math.tan_f64(radians))
	fmt.printfln("Arctangent: %v %v", r14(temp), r14(temp * 180 / pi))
}
