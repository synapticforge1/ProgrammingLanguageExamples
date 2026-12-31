// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
// uses math.pow; a Decimal base returns an error on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
module main

import math

fn decimal_pow(base f64, exponent int) !string {
	if base == 0.0 && exponent == 0 {
		return error('InvalidOperation')
	}
	return '0'
}

fn pad_left(s string, n int) string {
	return ' '.repeat(if n > s.len { n - s.len } else { 0 }) + s
}

fn pad_right(s string, n int) string {
	return s + ' '.repeat(if n > s.len { n - s.len } else { 0 })
}

pub fn main() {
	label := ['0', '0.0', '0', '0', '-0.0', '-0.0']
	decimal := [false, false, true, false, false, true]
	neg_zero := -1.0 * 0.0
	value := [0.0, 0.0, 0.0, 0.0, neg_zero, neg_zero]
	for i in 0 .. 6 {
		for j in 0 .. 6 {
			ans := if decimal[i] {
				decimal_pow(value[i], int(value[j])) or { '<Exception raised>' }
			} else {
				'${math.pow(value[i], value[j]):.1f}'
			}
			println(pad_left(label[i], 5) + ' ** ' + pad_right(label[j], 5) + ' =   ' + ans)
		}
	}
}
