// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared output. See ATTRIBUTION.md.
fn main() {
	divide(0, 40)
	divide(40, 0)
}

fn divide(x f64, y f64) {
	result := x / y
	if result.str().contains_any_substr(['inf', 'nan']) == true {
		println('Attempt to divide by zero')
		return
	}
	println(result)
}
