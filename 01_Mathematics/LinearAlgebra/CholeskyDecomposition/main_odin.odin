// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"

cholesky :: proc(a: [][]f64) -> [][]f64 {
	n := len(a)
	ret := make([][]f64, n)
	for i in 0 ..< n {
		ret[i] = make([]f64, n)
	}
	for r in 0 ..< n {
		for c in 0 ..= r {
			sum := 0.0
			if c == r {
				for i in 0 ..< c {
					sum += ret[c][i] * ret[c][i]
				}
				ret[c][c] = math.sqrt(a[c][c] - sum)
			} else {
				for i in 0 ..< c {
					sum += ret[r][i] * ret[c][i]
				}
				ret[r][c] = (a[r][c] - sum) / ret[c][c]
			}
		}
	}
	return ret
}

print_matrix :: proc(a: [][]f64) {
	for row in a {
		for x, c in row {
			if c > 0 {fmt.print(", ")}
			fmt.printf("%9.5f", x)
		}
		fmt.println()
	}
}

main :: proc() {
	test1 := [][]f64{{25, 15, -5}, {15, 18, 0}, {-5, 0, 11}}
	test2 := [][]f64{{18, 22, 54, 42}, {22, 70, 86, 62}, {54, 86, 174, 134}, {42, 62, 134, 106}}

	chol1 := cholesky(test1)
	chol2 := cholesky(test2)

	fmt.println("Test 1: ")
	print_matrix(test1)
	fmt.println()
	fmt.println("Lower Cholesky 1: ")
	print_matrix(chol1)
	fmt.println()
	fmt.println("Test 2: ")
	print_matrix(test2)
	fmt.println()
	fmt.println("Lower Cholesky 2: ")
	print_matrix(chol2)
}
