// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The page's extra check (N = Q*D + R) is left out, because the shared output has no line for it.

// Polynomials are coefficient vectors indexed by power:
// P[i] is the coefficient of x^i. Dividing N by D follows the
// task's pseudocode: repeatedly cancel the leading term of the
// running remainder with a shifted, scaled copy of D, recording
// each scale factor in the quotient. Example (from Wikipedia):
// (x^3 - 12x^2 - 42) / (x - 3) = x^2 - 9x - 27, remainder -123.

fn degree(p []f64) int {
	for i := p.len - 1; i >= 0; i-- {
		if p[i] != 0.0 {
			return i
		}
	}
	return -1
}

fn poly_long_division(n_in []f64, d []f64) ([]f64, []f64) {
	mut n := n_in.clone()
	mut q := []f64{len: n_in.len}
	ddeg := degree(d)
	for degree(n) >= ddeg && degree(n) >= 0 {
		ndeg := degree(n)
		shift := ndeg - ddeg
		factor := n[ndeg] / d[ddeg]
		q[shift] = factor
		for i in 0 .. d.len {
			n[i + shift] -= factor * d[i]
		}
		n[ndeg] = 0.0 // the leading term cancels exactly, by construction
	}
	return q, n
}

// the coefficients as a list; suffix follows a whole number ('' for the input, '.0' for the results)
fn fmt_poly(p []f64, suffix string) string {
	mut terms := []string{}
	for c in p {
		terms << if c == f64(i64(c)) { i64(c).str() + suffix } else { c.str() }
	}
	return '[' + terms.join(', ') + ']'
}

fn trimmed(p []f64) []f64 {
	d := degree(p)
	return if d < 0 { [0.0] } else { p[..d + 1] }
}

fn main() {
	n := [-42.0, 0.0, -12.0, 1.0] // x^3 - 12x^2 - 42
	d := [-3.0, 1.0, 0.0, 0.0] // x - 3
	println('POLYNOMIAL LONG DIVISION')
	println('  ${fmt_poly(n, '')} / ${fmt_poly(d, '')} =')
	q, r := poly_long_division(n, trimmed(d))
	println(' ${fmt_poly(trimmed(q), '.0')} remainder ${fmt_poly(trimmed(r), '.0')}')
}
