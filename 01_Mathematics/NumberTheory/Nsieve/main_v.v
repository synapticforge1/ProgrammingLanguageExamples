// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
import os

fn nsieve(n int) {
	mut count := 0
	mut flags := []bool{len: n}
	for i in 2 .. n {
		if !flags[i] {
			count++
			mut j := i << 1
			for j < n {
				flags[j] = true
				j += i
			}
		}
	}
	println('Primes up to ${n:8} ${count:8}')
}

fn main() {
	n := if os.args.len > 1 { os.args[1].int() } else { 4 }
	for i in 0 .. 3 {
		nsieve(10000 << (n - i))
	}
}
