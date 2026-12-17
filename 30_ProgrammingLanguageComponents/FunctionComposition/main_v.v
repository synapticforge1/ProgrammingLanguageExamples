// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// compose(f, g) returns the function x -> f(g(x)). V functions
// are first-class values, so compose is an ordinary function
// returning a closure that captures f and g.
import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

type RealFn = fn (f64) f64

fn compose_real(f RealFn, g RealFn) RealFn {
	return fn [f, g] (x f64) f64 {
		return f(g(x))
	}
}

// each value rounded to 14 significant digits (D74): the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up)
fn r14(x f64) string {
	mut buf := [64]u8{}
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.14g', x)
		return cstring_to_vstring(&char(&buf[0]))
	}
}

fn main() {
	sin_asin := compose_real(RealFn(math.sin), RealFn(math.asin))
	cos_acos := compose_real(RealFn(math.cos), RealFn(math.acos))
	cube_root := compose_real(fn (x f64) f64 {
		return math.pow(x, 3.0)
	}, fn (x f64) f64 {
		return math.pow(x, 1.0 / 3.0)
	})
	println('[${r14(sin_asin(0.5))}, ${r14(cos_acos(0.5))}, ${r14(cube_root(0.5))}]')
}
