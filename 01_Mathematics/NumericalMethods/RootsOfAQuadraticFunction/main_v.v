// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The stable form computes q = -(b + sign(b)*sqrt(b^2-4ac))/2 and the roots q/a and c/q, so the small root is not lost
// when |b| >> sqrt(|ac|). Non-real roots are returned as complex conjugates. Numbers print rounded to 14 significant
// digits (D74), because the last digits depend on the form of the formula.
import math
import math.complex

struct Roots {
	r1 complex.Complex
	r2 complex.Complex
}

fn solve(a f64, b f64, c f64) Roots {
	disc := b * b - 4 * a * c
	if disc >= 0 {
		s := math.sqrt(disc)
		q := if b >= 0 { -0.5 * (b + s) } else { -0.5 * (b - s) }
		return Roots{complex.complex(q / a, 0), complex.complex(c / q, 0)}
	}
	re := -b / (2 * a)
	im := math.sqrt(-disc) / (2 * a)
	return Roots{complex.complex(re, im), complex.complex(re, -im)}
}

// the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up); ".0" on a whole number
fn num(x f64) string {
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

fn cnum(z complex.Complex) string {
	if z.im == 0 {
		return num(z.re)
	}
	if z.re == 0 {
		return num(z.im) + 'i'
	}
	return num(z.re) + ' + ' + num(z.im) + 'i'
}

fn main() {
	equations := [
		[1.0, 22.0, -1323.0], // two distinct real roots
		[6.0, -23.0, 20.0], //   with a != 1.0
		[1.0, -1.0e9, 1.0], //   with one root near zero
		[1.0, 2.0, 1.0], // one real root (double root)
		[1.0, 0.0, 1.0], // two imaginary roots
		[1.0, 1.0, 1.0], // two complex roots
	]
	for e in equations {
		r := solve(e[0], e[1], e[2])
		println('Equation(${num(e[0])}, ${num(e[1])}, ${num(e[2])})')
		if r.r1.re == r.r2.re && r.r1.im == r.r2.im {
			println('X1,2 = ${cnum(r.r1)}')
		} else {
			println('X1 = ${cnum(r.r1)}, X2 = ${cnum(r.r2)}')
		}
	}
}
