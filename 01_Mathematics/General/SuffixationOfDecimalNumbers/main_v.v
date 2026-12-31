// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format. See ATTRIBUTION.md.
// Suffixation of decimal numbers, in V.
// The inverse of expansion: suffize(number, digits, kind) renders
// a decimal number with the largest metric (kind 10: K M G T P E
// Z Y X W V U, x10^3..x10^36) or binary (kind 2: Ki Mi Gi Ti Pi
// Ei Zi Yi Xi Wi Vi Ui, x2^10..x2^120) suffix that keeps the
// scaled value >= 1, optionally rounded to `digits` places past
// the decimal point (default: all significant digits). The sign
// is preserved, input commas are dropped, exponents are accepted,
// and the bare number 1.2e101 uses the optional googol suffix.
// Everything is computed on an exact big-integer decimal, so the
// rounding is decimal-correct rather than float-approximate.

import math.big

const metric_names = ['K', 'M', 'G', 'T', 'P', 'E', 'Z', 'Y', 'X', 'W', 'V', 'U']
const binary_names2 = ['Ki', 'Mi', 'Gi', 'Ti', 'Pi', 'Ei', 'Zi', 'Yi', 'Xi', 'Wi', 'Vi', 'Ui']

// parse "±digits[.digits][e±digits]" (commas ignored) -> coeff x 10^exp, signed coeff
fn parse_decimal(raw string) (big.Integer, int) {
	s := raw.trim_space().replace(',', '')
	mut i := 0
	mut neg := false
	if i < s.len && (s[i] == `+` || s[i] == `-`) {
		neg = s[i] == `-`
		i++
	}
	mut digits := ''
	mut frac := 0
	mut seen_dot := false
	for i < s.len && ((s[i] >= `0` && s[i] <= `9`) || s[i] == `.`) {
		if s[i] == `.` {
			seen_dot = true
		} else {
			digits += s[i].ascii_str()
			if seen_dot {
				frac++
			}
		}
		i++
	}
	mut exp := -frac
	if i < s.len && (s[i] == `e` || s[i] == `E`) {
		exp += s[i + 1..].int()
	}
	mut coeff := big.integer_from_string(digits) or { big.integer_from_int(0) }
	if neg {
		coeff = coeff * big.integer_from_int(-1)
	}
	return coeff, exp
}

fn pow10b(e int) big.Integer {
	mut r := big.integer_from_int(1)
	for _ in 0 .. e {
		r = r * big.integer_from_int(10)
	}
	return r
}

fn pow2b(e int) big.Integer {
	mut r := big.integer_from_int(1)
	for _ in 0 .. e {
		r = r * big.integer_from_int(2)
	}
	return r
}

// round (coeff x 10^exp / divisor) to `digits` decimals; digits < 0 keeps all
fn format_scaled(coeff big.Integer, exp int, divisor big.Integer, digits int) string {
	neg := coeff.str().starts_with('-')
	abs_coeff := if neg { coeff * big.integer_from_int(-1) } else { coeff }
	// exact rational value = abs_coeff x 10^exp / divisor
	mut num := abs_coeff
	mut den := divisor
	if exp >= 0 {
		num = num * pow10b(exp)
	} else {
		den = den * pow10b(-exp)
	}
	mut body := ''
	if digits >= 0 {
		scaled := num * pow10b(digits)
		mut q := scaled / den
		r := scaled % den
		if r * big.integer_from_int(2) >= den {
			q = q + big.integer_from_int(1)
		}
		qs := q.str()
		if digits == 0 {
			body = qs
		} else {
			mut padded := qs
			for padded.len <= digits {
				padded = '0' + padded
			}
			body = padded[..padded.len - digits] + '.' + padded[padded.len - digits..]
		}
	} else {
		// exact decimal expansion (denominator is 2^a, terminates)
		q := num / den
		mut r := num % den
		mut frac := ''
		for r.str() != '0' {
			r = r * big.integer_from_int(10)
			frac += (r / den).str()
			r = r % den
		}
		body = q.str()
		if frac.len > 0 {
			body += '.' + frac
		}
	}
	return (if neg { '-' } else { '' }) + body
}

fn suffize_raw(number string, digits int, kind int) string {
	coeff, exp := parse_decimal(number)
	if coeff.str() == '0' {
		return '0'
	}
	abs_coeff := if coeff.str().starts_with('-') {
		coeff * big.integer_from_int(-1)
	} else {
		coeff
	}
	// decimal order of magnitude: value in [10^(mag-1), 10^mag)
	digits_count := abs_coeff.str().len + exp
	if kind == 2 {
		// binary ladder: value / 2^(10k) >= 1  <=>  value >= 2^(10k)
		mut chosen := -1
		for k in 1 .. 13 {
			threshold := pow2b(10 * k)
			// compare abs value with threshold
			mut lhs := abs_coeff
			mut rhs := threshold
			if exp >= 0 {
				lhs = lhs * pow10b(exp)
			} else {
				rhs = rhs * pow10b(-exp)
			}
			if lhs >= rhs {
				chosen = k - 1
			}
		}
		if chosen < 0 {
			return format_scaled(coeff, exp, big.integer_from_int(1), digits)
		}
		return format_scaled(coeff, exp, pow2b(10 * (chosen + 1)), digits) + binary_names2[chosen]
	}
	// metric ladder
	if digits_count > 100 {
		g := format_scaled(coeff, exp - 100, big.integer_from_int(1), digits)
		return g + 'googol'
	}
	mut chosen := -1
	for k in 1 .. 13 {
		if digits_count > 3 * k {
			chosen = k - 1
		}
	}
	if chosen < 0 {
		return format_scaled(coeff, exp, big.integer_from_int(1), digits)
	}
	return format_scaled(coeff, exp - 3 * (chosen + 1), big.integer_from_int(1), digits) +
		metric_names[chosen]
}

// main_py keeps a leading + and, with no digits given, shows three decimals without trailing zeros
fn suffize(number string, digits int, kind int) string {
	sign := if number.trim_space().starts_with('+') { '+' } else { '' }
	if digits >= 0 {
		return sign + suffize_raw(number, digits, kind)
	}
	r := suffize_raw(number, 3, kind)
	mut end := 0
	for end < r.len && (r[end] == `-` || (r[end] >= `0` && r[end] <= `9`) || r[end] == `.`) {
		end++
	}
	mut body := r[..end].trim_right('0')
	body = body.trim_right('.')
	return sign + body + r[end..]
}

fn show(number string, digits int, kind int, base_given bool) {
	mut label := number
	if digits >= 0 || base_given {
		label += ' ' + (if digits >= 0 { digits.str() } else { 'None' })
	}
	if base_given {
		label += ' ' + kind.str()
	}
	println('${label} : ${suffize(number, digits, kind)}')
}

fn main() {
	show('87,654,321', -1, 10, false)
	show('-998,877,665,544,332,211,000', 3, 10, false)
	show('+112,233', 0, 10, false)
	show('16,777,216', 1, 10, false)
	show('456,789,100,000,000', 2, 10, false)
	show('456,789,100,000,000', 2, 10, true)
	show('456,789,100,000,000', 5, 2, true)
	show('456,789,100,000.000e+00', 0, 10, true)
	show('+16777216', -1, 2, true)
	show('1.2e101', -1, 10, false)
}
