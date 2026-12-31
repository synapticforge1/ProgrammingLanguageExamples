// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Matrix :: [2][2]int

matrix_mul :: proc(m1, m2: Matrix) -> Matrix {
	result: Matrix
	for r in 0..<2 {
		for c in 0..<2 {
			sum := 0
			for k in 0..<2 {
				sum += m1[r][k] * m2[k][c]
			}
			result[r][c] = sum
		}
	}
	return result
}

identity :: proc() -> Matrix {
	return Matrix{{1, 0}, {0, 1}}
}

matrix_exp :: proc(m: Matrix, pow_val: int) -> Matrix {
	assert(pow_val >= 0, "Only non-negative, integer powers allowed")
	accumulator := identity()
	for _ in 0..<pow_val {
		accumulator = matrix_mul(accumulator, m)
	}
	return accumulator
}

print_table :: proc(data: Matrix) {
	for row in data {
		fmt.printfln("%5d %5d", row[0], row[1])
	}
}

main :: proc() {
	m := Matrix{{3, 2}, {2, 1}}
	for i in 0..<11 {
		fmt.printfln("\n%d:", i)
		print_table(matrix_exp(m, i))
	}
}
