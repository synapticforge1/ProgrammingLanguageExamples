// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and math.e, each rounded to 14 significant digits with the C library's %.14g, D74). See ATTRIBUTION.md.
import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

// 14 significant digits: the C library's "%.14g" rounds an exact tie to the even digit (V's own formatting rounds it up)
fn fmt(x f64) string {
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.14g', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	return s
}

const epsilon = 1.0e-15
 
fn main() {
    mut fact := u64(1)
    mut e := 2.0
    mut n := u64(2)
    for {
        e0 := e
        fact *= n
        n++
        e += 1.0 / f64(fact)
        if math.abs(e - e0) < epsilon {
            break
        }
    }
    println('Computed e = ${fmt(e)}')
    println('Real e = ${fmt(math.e)}')
}
