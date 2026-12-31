// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (the list of main_py.py, n = 1 to 5, math.pi instead of 3.14, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

// each value rounded to 14 significant digits (D74): the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up); ".0" on a whole number
fn fmt(x f64) string {
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.14g', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	if !s.contains('.') && !s.contains('e') {
		return s + '.0'
	}
	return s
}

fn main() {
	for n in 1 .. 6 {
		mut parts := []string{}
		for root in 0 .. n {
			mut real := math.cos(2 * math.pi * f64(root) / f64(n))
			mut imag := math.sin(2 * math.pi * f64(root) / f64(n))
			if math.abs(real) < 1e-6 {
				real = 0.0
			}
			if math.abs(imag) < 1e-6 {
				imag = 0.0
			}
			if root == 0 {
				parts << '1'
			} else if imag == 0.0 {
				parts << fmt(real)
			} else if real == 0.0 {
				parts << '${fmt(imag)}i'
			} else {
				parts << '${fmt(real)} + ${fmt(imag)}i'
			}
		}
		println('[' + parts.join(', ') + ']')
	}
}
