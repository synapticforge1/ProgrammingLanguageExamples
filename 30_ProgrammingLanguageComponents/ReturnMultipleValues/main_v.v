// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn addsub(x int, y int) (int, int) {
	return x + y, x - y
}

fn main() {
	sum, difference := addsub(33, 12)
	println('33 + 12 = ${sum}')
	println('33 - 12 = ${difference}')
}
