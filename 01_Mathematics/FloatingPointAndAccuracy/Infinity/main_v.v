// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import math

fn show(x f64) {
	println(math.is_inf(x, 0))
	println(!math.is_inf(x, 0) && !math.is_nan(x))
	println('${x < 0} ${x > 0}')
}

fn main() {
	mut x := 1.5 // type of x determined by literal
	// that this compiles demonstrates that PosInf returns same type as x,
	// the type specified by the task.
	x = math.inf(1)
	show(x)
	show(-x)
}
