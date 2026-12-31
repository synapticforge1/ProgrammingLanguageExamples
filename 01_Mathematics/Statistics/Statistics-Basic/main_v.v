// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data; the naive method is added. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
import math

struct Rand {
mut:
	state i64 = 1
}

fn (mut r Rand) f64() f64 {
	r.state = r.state * 48271 % 2147483647
	return f64(r.state) / 2147483647.0
}

fn main() {
	mut rand := Rand{}
	sample(mut rand, 10)
	sample(mut rand, 100)
	sample(mut rand, 1000)
	sample(mut rand, 10000)
	sample(mut rand, 100000)
}

fn sample(mut rand Rand, n int) {
	// generate data
	mut d := []f64{len: n}
	for i in 0 .. d.len {
		d[i] = rand.f64()
	}
	println('\n##\n## ${n} numbers\n##')
	// show mean, standard deviation
	mut sum, mut ssq := f64(0), f64(0)
	for s in d {
		sum += s
		ssq += s * s
	}
	m := sum / f64(n)
	mut sdq := f64(0)
	for s in d {
		sdq += (s - m) * (s - m)
	}
	println('  Naive  method: sd: ${math.sqrt(sdq / f64(n)):.6f}, mean: ${m:.6f}')
	println('  Second method: sd: ${math.sqrt(ssq / f64(n) - m * m):.6f}, mean: ${m:.6f}')
	println('')
	// show histogram
	mut h := []int{len: 10}
	for s in d {
		h[int(s * 10)]++
	}
	mut most := 0
	for c in h {
		if c > most {
			most = c
		}
	}
	for i, c in h {
		println('${f64(i) / 10:.1f}: ' + '+'.repeat(c * 50 / most))
	}
	println('')
}
