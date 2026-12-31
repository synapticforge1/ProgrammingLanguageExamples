// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

mat_mult :: proc(m, n, p: int, a, b, c: []f64) {
	for row in 0 ..< m {
		for col in 0 ..< p {
			c[row * p + col] = 0
			for i in 0 ..< n {
				c[row * p + col] += a[row * n + i] * b[i * p + col]
			}
		}
	}
}

mat_show :: proc(m, p: int, a: []f64) {
	for row in 0 ..< m {
		fmt.print("[")
		for col in 0 ..< p {
			if col > 0 {
				fmt.print(", ")
			}
			fmt.printf("%8.2f", a[row * p + col])
		}
		fmt.println("]")
	}
}

main :: proc() {
	a := [12]f64{-1, 1, 4, 6, -4, 2, -3, 5, 0, 3, 7, -2}
	b := [12]f64{-1, 1, 4, 8, 6, 9, 10, 2, 11, -4, 5, -3}
	c: [16]f64

	mat_mult(4, 3, 4, a[:], b[:], c[:])
	mat_show(4, 4, c[:])
}
