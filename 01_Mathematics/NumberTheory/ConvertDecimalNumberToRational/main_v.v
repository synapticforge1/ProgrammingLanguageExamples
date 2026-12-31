// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Convert decimal number to rational in V.
// Parses a finite decimal string exactly (big integers, so any
// number of digits works) and reduces the fraction to lowest terms.
// A truncated repeating decimal is converted as the finite decimal
// it literally is, e.g. 0.9054054 -> 4527027/5000000, as the task's
// acceptable-output note prescribes.
import math.big

fn bi(n int) big.Integer {
	return big.integer_from_int(n)
}

fn big_gcd(a big.Integer, b big.Integer) big.Integer {
	mut x := a
	mut y := b
	for y.str() != '0' {
		r := x % y
		x = y
		y = r
	}
	return x
}

fn decimal_to_rational(s string) (big.Integer, big.Integer) {
	mut t := s.trim_space()
	mut neg := false
	if t.starts_with('-') {
		neg = true
		t = t[1..]
	} else if t.starts_with('+') {
		t = t[1..]
	}
	parts := t.split('.')
	int_part := if parts[0] == '' { '0' } else { parts[0] }
	frac_part := if parts.len > 1 { parts[1] } else { '' }
	mut num := big.integer_from_string(int_part + frac_part) or { bi(0) }
	mut den := bi(1)
	for _ in 0 .. frac_part.len {
		den = den * bi(10)
	}
	g := big_gcd(num, den)
	num = num / g
	den = den / g
	if neg {
		num = num.neg()
	}
	return num, den
}

fn main() {
	for f in [0.9054054, 0.518518, 0.75] {
		s := f.str()
		num, den := decimal_to_rational(s)
		println('${s} ${num.str()}/${den.str()}')
	}
	for s in ['0.9054054', '0.518518', '0.75'] {
		num, den := decimal_to_rational(s)
		println('${s} ${num.str()}/${den.str()}')
	}
}
