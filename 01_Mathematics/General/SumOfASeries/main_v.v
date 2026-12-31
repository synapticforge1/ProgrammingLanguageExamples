// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
	mut sum := f64(0)
	for i := 1e3; i > 0; i-- {
		sum += 1 / (i * i)
	}
	println('${sum:.14f}')
}
