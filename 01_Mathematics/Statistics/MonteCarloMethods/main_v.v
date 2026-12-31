// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
module main

const m = i64(2147483647)

struct Minstd {
mut:
	state i64 = 1
}

fn (mut r Minstd) coordinate() i64 {
	r.state = r.state * 48271 % m
	return 2 * r.state - m
}

// estimate_pi runs one Monte Carlo simulation with n random points.
fn estimate_pi(n int, mut r Minstd) f64 {
	mut inside := 0
	for _ in 0 .. n {
		x := r.coordinate()
		y := r.coordinate()
		if x * x + y * y < m * m {
			inside++
		}
	}
	return 4.0 * f64(inside) / f64(n)
}

fn main() {
	mut r := Minstd{}
	for n in [1000, 1000000, 10000000] {
		est := estimate_pi(n, mut r)
		println('${est:.7f}')
	}
}
