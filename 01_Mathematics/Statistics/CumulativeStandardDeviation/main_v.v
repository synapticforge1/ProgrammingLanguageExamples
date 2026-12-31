// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared output format; its check against the direct definition allows a rounding difference. See ATTRIBUTION.md.
// A stateful accumulator (Welford's online algorithm) that accepts
// floating-point numbers one at a time and returns the running
// *population* standard deviation (no Bessel correction) of all
// values seen so far. Demonstrated on {2, 4, 4, 4, 5, 5, 7, 9}, whose
// final standard deviation is exactly 2; every running value is also
// checked against the direct two-pass definition.
import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

struct RunningStats {
mut:
	n    int
	mean f64
	m2   f64 // sum of squared deviations from the current mean
}

fn (mut s RunningStats) push(x f64) f64 {
	s.n++
	delta := x - s.mean
	s.mean += delta / f64(s.n)
	s.m2 += delta * (x - s.mean)
	return s.sd()
}

fn (s RunningStats) sd() f64 {
	if s.n == 0 {
		return 0
	}
	mut var_pop := s.m2 / f64(s.n)
	if var_pop < 0 {
		var_pop = 0 // guard against a negative rounding residue
	}
	return math.sqrt(var_pop)
}

fn direct_sd(xs []f64) f64 {
	mut mean := 0.0
	for x in xs {
		mean += x
	}
	mean /= f64(xs.len)
	mut ss := 0.0
	for x in xs {
		ss += (x - mean) * (x - mean)
	}
	return math.sqrt(ss / f64(xs.len))
}

// 14 significant digits (D74), plus ".0" on a whole number, like Python's repr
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
	data := [2.0, 4, 4, 4, 5, 5, 7, 9]
	mut stats := RunningStats{}
	for i, x in data {
		sd := stats.push(x)
		// Note (64-bit floats): two formulas for the same value rarely agree to the last bit (the fifth result ends in ...713 or
		// ...712), so sd == direct_sd(...) would fail and the check allows a difference of 1e-12.
		assert math.abs(sd - direct_sd(data[..i + 1])) < 1e-12
		println('${int(x)}, ${fmt(sd)}')
	}
	assert math.abs(stats.sd() - 2.0) < 1e-12
}
