// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (phi and the error printed with the C library's %.14g, 14 significant digits, D74). See ATTRIBUTION.md.
import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

// 14 significant digits (D74): the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up);
// the Windows C library writes three exponent digits (e-006), so the exponent is rewritten with two (Python's repr)
fn fmt(x f64) string {
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.14g', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	if s.contains('e') {
		i := s.index('e') or { 0 }
		e := s[i + 1..].int()
		sign := if e < 0 { '-' } else { '+' }
		a := if e < 0 { -e } else { e }
		return s[..i] + 'e' + sign + (if a < 10 { '0' } else { '' }) + a.str()
	}
	return s
}

fn main() {
    limit := 1e-5
	mut old_phi := 1.0
	mut iters := 0
    mut phi, mut actual_phi := f64(0), f64(0)
    for {
        phi = 1 + 1 / old_phi
        iters++
        if math.abs(phi - old_phi) <= limit {break}
        old_phi = phi
    }
    println("Final value of phi : ${fmt(phi)}")
    actual_phi = (1.0 + math.sqrt(5.0)) / 2.0
    println("Number of iterations : ${iters}")
    println("Error (approx) : ${fmt(phi - actual_phi)}")
}
