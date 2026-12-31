// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

sum_digits :: proc(num: i64, base: i64) -> i64 {
	n := num < 0 ? -num : num
	sum: i64 = 0
	for n >= base {
		sum += n % base
		n /= base
	}
	return sum + n
}

main :: proc() {
	fmt.println(sum_digits(1, 10))
	fmt.println(sum_digits(12345, 10))
	fmt.println(sum_digits(-123045, 10))
	fmt.println(sum_digits(0xfe, 16))
	fmt.println(sum_digits(0xf0e, 16))
}
