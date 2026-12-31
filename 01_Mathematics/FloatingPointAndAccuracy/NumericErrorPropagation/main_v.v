// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format. See ATTRIBUTION.md.
// Numeric error propagation in V.
// An Uncertain is a value with an associated one-sigma error.
// Operator overloads implement the task's propagation rules for
// independent quantities: errors add in quadrature for + and -,
// relative errors add in quadrature for * and /, and a^c scales
// the relative error by |c|. The demonstration computes the
// distance between p1 = (100 +/- 1.1, 50 +/- 1.2) and
// p2 = (200 +/- 2.2, 100 +/- 2.3) with d = sqrt(dx^2 + dy^2);
// squaring goes through pow (not u*u, which would wrongly treat
// the two factors as independent).
import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

struct Uncertain {
	value f64
	err   f64
}

fn uncertain(v f64, e f64) Uncertain {
	return Uncertain{
		value: v
		err: e
	}
}

fn (a Uncertain) + (b Uncertain) Uncertain {
	return Uncertain{a.value + b.value, math.sqrt(a.err * a.err + b.err * b.err)}
}

fn (a Uncertain) - (b Uncertain) Uncertain {
	return Uncertain{a.value - b.value, math.sqrt(a.err * a.err + b.err * b.err)}
}

fn (a Uncertain) * (b Uncertain) Uncertain {
	v := a.value * b.value
	rel := math.sqrt((a.err / a.value) * (a.err / a.value) +
		(b.err / b.value) * (b.err / b.value))
	return Uncertain{v, math.abs(v) * rel}
}

fn (a Uncertain) / (b Uncertain) Uncertain {
	v := a.value / b.value
	rel := math.sqrt((a.err / a.value) * (a.err / a.value) +
		(b.err / b.value) * (b.err / b.value))
	return Uncertain{v, math.abs(v) * rel}
}

fn (a Uncertain) pow(c f64) Uncertain {
	v := math.pow(a.value, c)
	return Uncertain{v, math.abs(v * c * (a.err / a.value))}
}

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

fn (a Uncertain) str() string {
	return 'I(value=${fmt(a.value)}, delta=${fmt(a.err)})'
}

fn main() {
	x1 := uncertain(100.0, 1.1)
	y1 := uncertain(50.0, 1.2)
	x2 := uncertain(200.0, 2.2)
	y2 := uncertain(100.0, 2.3)
	dx := x1 - x2
	dy := y1 - y2
	d := (dx.pow(2) + dy.pow(2)).pow(0.5)
	println('Distance between points')
	println('  p1: (${x1}, ${y1})')
	println('  and p2: (${x2}, ${y2})')
	println('  = ${d}')
}
