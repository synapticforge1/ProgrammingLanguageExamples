// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Gibbons' unbounded spigot with core:math/big; scratch values are reused and small multipliers use the *_digit procedures.
package main

import "core:fmt"
import "core:math/big"

main :: proc() {
	q, r, t, a, b, c, nr, quo: big.Int
	defer big.int_destroy(&q, &r, &t, &a, &b, &c, &nr, &quo)
	big.int_set_from_integer(&q, 1)
	big.int_set_from_integer(&r, 0)
	big.int_set_from_integer(&t, 1)
	k: big.DIGIT = 1
	n: big.DIGIT = 3
	l: big.DIGIT = 3

	count := 0
	for count < 1000 {
		// 4q + r - t < n t
		big.int_mul_digit(&a, &q, 4)
		big.int_add(&a, &a, &r)
		big.int_sub(&a, &a, &t)
		big.int_mul_digit(&b, &t, n)
		if cmp, _ := big.int_compare(&a, &b); cmp < 0 {
			fmt.print(n)
			count += 1
			if count % 40 == 0 {
				fmt.println()
			}
			// nr = 10 (r - n t)
			big.int_sub(&nr, &r, &b)
			big.int_mul_digit(&nr, &nr, 10)
			// n = 10 (3q + r) // t - 10 n
			big.int_mul_digit(&a, &q, 3)
			big.int_add(&a, &a, &r)
			big.int_mul_digit(&a, &a, 10)
			big.int_div(&quo, &a, &t)
			qv, _ := big.int_get(&quo, big.DIGIT)
			n = qv - 10 * n
			big.int_mul_digit(&q, &q, 10)
			big.int_copy(&r, &nr)
		} else {
			// nr = (2q + r) l
			big.int_mul_digit(&nr, &q, 2)
			big.int_add(&nr, &nr, &r)
			big.int_mul_digit(&nr, &nr, l)
			// nn = (q (7k) + 2 + r l) // (t l)
			big.int_mul_digit(&a, &q, 7 * k)
			big.int_add_digit(&a, &a, 2)
			big.int_mul_digit(&b, &r, l)
			big.int_add(&a, &a, &b)
			big.int_mul_digit(&c, &t, l)
			big.int_div(&quo, &a, &c)
			qv, _ := big.int_get(&quo, big.DIGIT)
			big.int_mul_digit(&q, &q, k)
			big.int_copy(&t, &c)
			l += 2
			k += 1
			n = qv
			big.int_copy(&r, &nr)
		}
	}
}
