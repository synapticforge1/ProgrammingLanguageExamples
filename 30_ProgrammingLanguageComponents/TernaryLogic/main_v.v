// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import math

fn main() {
	// 1.0 is true, 0.5 is maybe, 0 is false (the RC solution's encoding)
	aa := [f64(0), 1.0, 0.5]
	mut res := "\nTrit logical inverse, '~'\n"

	for a in aa {
		res += '  ~' + name(a, true) + ' = ' + name(ternary_not(a), false) + '\n'
	}

	res += "\nTrit logical and, '&'\n"
	for a in aa {
		for b in aa {
			res += '  ' + name(a, true) + ' & ' + name(b, true) + ' = ' + name(ternary_and(a, b), false) + '\n'
		}
	}

	res += "\nTrit logical or, '|'\n"
	for a in aa {
		for b in aa {
			res += '  ' + name(a, true) + ' | ' + name(b, true) + ' = ' + name(ternary_or(a, b), false) + '\n'
		}
	}

	res += "\nTrit logical exclusive-or, '^'\n"
	for a in aa {
		for b in aa {
			res += '  ' + name(a, true) + ' ^ ' + name(b, true) + ' = ' + name(ternary_xor(a, b), false) + '\n'
		}
	}
	print(res)
}

// names as the other languages print them: operands padded to five columns
fn name(a f64, padded bool) string {
	if a == 1 {
		return if padded { 'TRUE ' } else { 'TRUE' }
	}
	if a == 0 {
		return 'FALSE'
	}
	return 'MAYBE'
}

fn ternary_not(a f64) f64 {
	return math.abs(a - 1)
}

fn ternary_and(a f64, b f64) f64 {
	return if a < b { a } else { b }
}

fn ternary_or(a f64, b f64) f64 {
	return if a > b { a } else { b }
}

fn ternary_if_then(a f64, b f64) f64 {
	return if a == 1 { b } else if a == 0 { 1 } else if a + b > 1 { 1 } else { 0.5 }
}

fn ternary_equiv(a f64, b f64) f64 {
	return if a == b { 1 } else if a == 1 { b } else if b == 1 { a } else { 0.5 }
}

// exclusive-or: maybe if either operand is maybe, else true when they differ
// (the negated ternary_equiv above would give false for maybe ^ maybe)
fn ternary_xor(a f64, b f64) f64 {
	return if a == 0.5 || b == 0.5 { 0.5 } else if a == b { 0 } else { 1 }
}
