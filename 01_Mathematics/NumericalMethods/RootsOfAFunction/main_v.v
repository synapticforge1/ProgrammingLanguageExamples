// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints what main_py.py prints: each step of the scan that hits a root or passes one. The bisection is left out,
// and x is stepped by adding, as in main_py.py, not worked out from a step number.
fn f(x f64) f64 {
	return x * x * x - 3 * x * x + 2 * x
}

fn main() {
	a, b, step := -1.0, 3.0, 0.001
	mut pf := f(a)
	mut x := a
	for x <= b {
		fx := f(x)
		if fx == 0 {
			println('Root found at ${x:.6e}')
		} else if (fx > 0) != (pf > 0) {
			println('Root found near ${x:.6e}')
		}
		pf = fx
		x += step
	}
}
