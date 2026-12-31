// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (the first 1000 digits, 40 per line, no decimal point). See ATTRIBUTION.md.
// Pi (Rosetta Code): Gibbons' unbounded spigot algorithm with arbitrary-precision integers.
import math.big

fn main() {
	mut q := big.integer_from_int(1)
	mut r := big.integer_from_int(0)
	mut t := big.integer_from_int(1)
	mut k := big.integer_from_int(1)
	mut n := big.integer_from_int(3)
	mut l := big.integer_from_int(3)
	two := big.integer_from_int(2)
	three := big.integer_from_int(3)
	four := big.integer_from_int(4)
	seven := big.integer_from_int(7)
	ten := big.integer_from_int(10)
	one := big.integer_from_int(1)
	mut count := 0
	for count < 1000 {
		if four * q + r - t < n * t {
			// Produce digit n.
			print(n.int().str())
			count++
			if count % 40 == 0 {
				println('')
			}
			nq := ten * q
			nr := ten * (r - n * t)
			nn := (ten * (three * q + r)) / t - ten * n
			q, r, n = nq, nr, nn
		} else {
			// Consume the next series term.
			nq := q * k
			nr := (two * q + r) * l
			nt := t * l
			nk := k + one
			nn := (q * (seven * k + two) + r * l) / (t * l)
			nl := l + two
			q, r, t, k, n, l = nq, nr, nt, nk, nn, nl
		}
	}
}
