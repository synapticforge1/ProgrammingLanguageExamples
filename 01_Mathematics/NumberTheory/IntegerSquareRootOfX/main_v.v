// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (RC's Newton-iteration isqrt_big and with_commas kept; only the printing follows main_py.py). See ATTRIBUTION.md.
// Exact integer square root by Newton iteration on big integers: no floating point anywhere, so it stays correct for
// the odd powers 7^1 .. 7^73, which reach 62 decimal digits.
import math.big

fn isqrt_big(n big.Integer) big.Integer {
	zero := big.integer_from_int(0)
	one := big.integer_from_int(1)
	two := big.integer_from_int(2)
	if n == zero {
		return zero
	}
	mut x := n
	mut y := (x + one) / two
	for y < x {
		x = y
		y = (x + n / x) / two
	}
	return x
}

fn with_commas(s string) string {
	mut out := ''
	for i, ch in s {
		if i > 0 && (s.len - i) % 3 == 0 {
			out += ','
		}
		out += ch.ascii_str()
	}
	return out
}

fn pad_left(s string, w int) string {
	if s.len >= w {
		return s
	}
	return ' '.repeat(w - s.len) + s
}

fn main() {
	println('The integer square root of integers from 0 to 65 are:')
	mut line := ''
	for i in 0 .. 66 {
		line += isqrt_big(big.integer_from_int(i)).str() + ' '
	}
	println(line)
	println('')
	println('The integer square roots of powers of 7 from 7^1 up to 7^73 are:')
	println('power                                    7 ^ power                                                 integer square root')
	println('----- --------------------------------------------------------------------------------- -----------------------------------------')
	seven := big.integer_from_int(7)
	for e in 1 .. 74 {
		if e % 2 == 1 {
			power := seven.pow(u32(e))
			println('${pad_left(e.str(), 2)} ${pad_left(with_commas(power.str()), 84)}   ${pad_left(with_commas(isqrt_big(power).str()), 41)}')
		}
	}
}
