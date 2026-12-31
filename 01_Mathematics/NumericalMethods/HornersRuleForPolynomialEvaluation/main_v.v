// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn horner(x i64, c []i64) i64 {
	mut acc := i64(0)
	for i := c.len - 1; i >= 0; i-- {
		acc = acc * x + c[i]
	}
	return acc
}

fn main() {
	println(horner(3, [i64(-19), 7, -4, 6]))
}
