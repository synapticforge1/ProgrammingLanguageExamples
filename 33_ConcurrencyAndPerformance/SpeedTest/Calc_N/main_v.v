// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
// Note: `v` builds without optimization unless told to; build a speed test with `v -prod`.
import runtime
import time

fn partial(n i64, a1 i64) i64 {
	mut acc := i64(0)
	r1 := n - a1
	for a2 := a1; a2 <= r1 / 7; a2++ {
		r2 := r1 - a2
		x2 := a1 ^ a2
		for a3 := a2; a3 <= r2 / 6; a3++ {
			r3 := r2 - a3
			x3 := x2 ^ a3
			for a4 := a3; a4 <= r3 / 5; a4++ {
				r4 := r3 - a4
				x4 := x3 ^ a4
				for a5 := a4; a5 <= r4 / 4; a5++ {
					r5 := r4 - a5
					x5 := x4 ^ a5
					for a6 := a5; a6 <= r5 / 3; a6++ {
						r6 := r5 - a6
						x6 := x5 ^ a6
						for a7 := a6; a7 <= r6 / 2; a7++ {
							a8 := r6 - a7
							acc += x6 ^ a7 ^ a8
						}
					}
				}
			}
		}
	}
	return acc
}

// One thread per CPU core; thread k takes a1 = 1 + k, 1 + k + cores, ...
fn worker(n i64, first i64, step i64) i64 {
	mut sum := i64(0)
	for a1 := first; a1 <= n / 8; a1 += step {
		sum += partial(n, a1)
	}
	return sum
}

fn calc_n(n i64) {
	sw := time.new_stopwatch()
	cores := i64(runtime.nr_cpus())
	mut threads := []thread i64{}
	for k in 0 .. cores {
		threads << spawn worker(n, 1 + k, cores)
	}
	mut total := i64(0)
	for t in threads {
		total += t.wait()
	}
	println('n = ${n}, ans = ${total}')
	secs := f64(sw.elapsed().nanoseconds()) / 1e9
	eprintln("n = ${n}, cost = ${secs:.6f}s")
}

fn main() {
	for n in [i64(100), 160, 300, 400, 500, 600] {
		calc_n(n)
	}
}
