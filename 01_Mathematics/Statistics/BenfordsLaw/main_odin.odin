// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:math/big"

COUNT :: 1000

generate_fibonacci :: proc(fib: []big.Int) {
	big.int_set_from_integer(&fib[0], 1)
	big.int_set_from_integer(&fib[1], 1)
	for i in 2 ..< len(fib) {
		big.int_add(&fib[i], &fib[i - 2], &fib[i - 1])
	}
}

main :: proc() {
	numbers := make([]big.Int, COUNT)
	generate_fibonacci(numbers)

	first_digits: [10]int
	for &number in numbers {
		text, _ := big.itoa(&number)
		first_digits[text[0] - '0'] += 1
	}

	fmt.printf("%-12s%-12s%-12s\n", "digit", "actual", "expected")
	for i in 1 ..< 10 {
		actual := f64(first_digits[i]) / f64(len(numbers))
		expected := math.log10(1 + 1 / f64(i))
		fmt.printf("%-12d%-12.6f%-12.6f\n", i, actual, expected)
	}
}
