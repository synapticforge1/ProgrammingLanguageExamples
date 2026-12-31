// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Transliterated from main_py.py (Rosetta Code has no Odin solution); the big integer is core:math/big. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math/big"
import "core:strings"

isqrt :: proc(x: ^big.Int) -> (r: ^big.Int) {
	q, z, t := &big.Int{}, &big.Int{}, &big.Int{}
	defer big.destroy(q, z, t)
	r = new(big.Int)
	big.set(q, 1)
	for c, _ := big.int_compare(q, x); c <= 0; c, _ = big.int_compare(q, x) {
		big.int_shl(q, q, 2)
	}
	big.int_copy(z, x)
	big.set(r, 0)
	for c, _ := big.int_compare_digit(q, 1); c > 0; c, _ = big.int_compare_digit(q, 1) {
		big.int_shr(q, q, 2)
		big.int_sub(t, z, r)
		big.int_sub(t, t, q)
		big.int_shr(r, r, 1)
		neg, _ := big.is_negative(t)
		if !neg {
			big.int_copy(z, t)
			big.int_add(r, r, q)
		}
	}
	return
}

// decimal digits with commas, left-padded to width
format :: proc(x: ^big.Int, width: int) -> string {
	s, _ := big.int_itoa_string(x, 10)
	n := len(s)
	for n > 0 && s[n - 1] == 0 {
		n -= 1
	}
	b := strings.builder_make()
	for i in 0 ..< n {
		if i > 0 && (n - i) % 3 == 0 {
			strings.write_byte(&b, ',')
		}
		strings.write_byte(&b, s[i])
	}
	body := strings.to_string(b)
	out := strings.builder_make()
	for _ in len(body) ..< width {
		strings.write_byte(&out, ' ')
	}
	strings.write_string(&out, body)
	return strings.to_string(out)
}

main :: proc() {
	fmt.println("The integer square root of integers from 0 to 65 are:")
	for i in 0 ..= 65 {
		x := &big.Int{}
		big.set(x, i)
		r := isqrt(x)
		s, _ := big.int_itoa_string(r, 10)
		n := len(s)
		for n > 0 && s[n - 1] == 0 {
			n -= 1
		}
		fmt.printf("%s ", s[:n])
	}
	fmt.println()

	fmt.println("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:")
	fmt.println("power                                    7 ^ power                                                 integer square root")
	fmt.println("----- --------------------------------------------------------------------------------- -----------------------------------------")
	pow7 := &big.Int{}
	big.set(pow7, 7)
	for i := 1; i <= 73; i += 2 {
		r := isqrt(pow7)
		fmt.printf("%2d %s   %s\n", i, format(pow7, 84), format(r, 41))
		big.int_mul_digit(pow7, pow7, 49)
	}
}
