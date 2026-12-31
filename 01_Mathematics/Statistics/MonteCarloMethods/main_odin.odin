// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
package main

import "core:fmt"

M :: i64(2147483647)
state: i64 = 1

coordinate :: proc() -> i64 {
	state = state * 48271 % M
	return 2 * state - M
}

estimate_pi :: proc(throws: int) -> f64 {
	hits := 0
	for _ in 0 ..< throws {
		x := coordinate()
		y := coordinate()
		if x * x + y * y < M * M {
			hits += 1
		}
	}
	return 4.0 * f64(hits) / f64(throws)
}

main :: proc() {
	for throws in ([]int{1000, 1000000, 10000000}) {
		fmt.printf("%.7f\n", estimate_pi(throws))
	}
}
