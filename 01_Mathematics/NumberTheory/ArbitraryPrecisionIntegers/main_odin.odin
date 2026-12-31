// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Transliterated from main_py.py (Rosetta Code has no Odin solution); the power uses Odin's core:math/big. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math/big"

main :: proc() {
	a: big.Int
	defer big.destroy(&a)
	// 5 ** (4 ** (3 ** 2)): 3**2 = 9, 4**9 = 262144
	exponent := 1
	for _ in 0 ..< 9 {
		exponent *= 4
	}
	err := big.int_pow_int(&a, 5, exponent)
	if err != nil {
		fmt.println("error", err)
		return
	}
	s, serr := big.int_itoa_string(&a, 10)
	defer delete(s)
	if serr != nil {
		fmt.println("error", serr)
		return
	}
	// the string may end in a NUL
	n := len(s)
	for n > 0 && s[n - 1] == 0 {
		n -= 1
	}
	s = s[:n]
	fmt.printf("5**4**3**2 = %s...%s and has %d digits\n", s[:20], s[n - 20:], n)
}
