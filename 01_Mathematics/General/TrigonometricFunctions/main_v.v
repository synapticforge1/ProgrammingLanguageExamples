// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Each value is printed through the C library's "%.14g" (D74): 14 significant digits, an exact tie to the even digit (strsci rounds it up).
import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

fn g14(x f64) string {
	mut buf := [64]u8{}
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.14g', x)
		return cstring_to_vstring(&char(&buf[0]))
	}
}

fn rad2deg(r f64) f64 {
	return r * 180.0 / math.pi
}

fn deg2rad(d f64) f64 {
	return d * math.pi / 180.0
}

fn main() {
	rad := math.pi / 4.0
	deg := 45.0
	println('Sine: ${g14(math.sin(rad))} ${g14(math.sin(deg2rad(deg)))}')
	println('Cosine: ${g14(math.cos(rad))} ${g14(math.cos(deg2rad(deg)))}')
	println('Tangent: ${g14(math.tan(rad))} ${g14(math.tan(deg2rad(deg)))}')
	arcsine := math.asin(math.sin(rad))
	println('Arcsine: ${g14(arcsine)} ${g14(rad2deg(arcsine))}')
	arccosine := math.acos(math.cos(rad))
	println('Arccosine: ${g14(arccosine)} ${g14(rad2deg(arccosine))}')
	arctangent := math.atan(math.tan(rad))
	println('Arctangent: ${g14(arctangent)} ${g14(rad2deg(arctangent))}')
}
