// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The Fibonacci numbers are doubles, as on Rosetta Code: the rounding error stays below 2e-15 (relative), and no inexact one lies
// closer than 2.9e-4 (relative) to a number where the first digit changes, so all 1000 first digits are right.
import math

fn fib1000() []f64 {
	mut a, mut b, mut r := 0.0, 1.0, []f64{len: 1000}
	for i in 0 .. r.len {
		r[i], a, b = b, b, b + a
	}
	return r
}

fn main() {
	show(fib1000())
}

fn show(c []f64) {
	mut f := [9]int{}
	for v in c {
		f['${v}'[0] - `1`]++
	}
	println('${'digit':-12}${'actual':-12}${'expected':-12}')
	for i, n in f {
		println('${i + 1:-12}${f64(n) / f64(c.len):-12.6f}${math.log10(1 + 1 / f64(i + 1)):-12.6f}')
	}
}
