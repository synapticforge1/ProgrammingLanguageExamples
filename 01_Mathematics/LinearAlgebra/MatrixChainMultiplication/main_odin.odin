// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
aux :: proc(n, k: int) -> [dynamic]string {
	r: [dynamic]string
	if n == 1 {
		append(&r, fmt.aprintf("%d", k))
	} else if n == 2 {
		append(&r, fmt.aprintf("[%d, %d]", k, k + 1))
	} else {
		for i in 1 ..< n {
			us := aux(i, k)
			vs := aux(n - i, k + i)
			for u in us {
				for v in vs {
					append(&r, fmt.aprintf("[%s, %s]", u, v))
				}
			}
		}
	}
	return r
}

order :: proc(sb: ^strings.Builder, s: [][]int, i, j: int) {
	if i == j {
		strings.write_byte(sb, u8(i + 65))
	} else {
		strings.write_string(sb, "(")
		order(sb, s, i, s[i][j])
		order(sb, s, s[i][j] + 1, j)
		strings.write_string(sb, ")")
	}
}

run :: proc(dims: []int) {
	n := len(dims) - 1
	m := make([][]int, n)
	s := make([][]int, n)
	for i in 0 ..< n {
		m[i] = make([]int, n)
		s[i] = make([]int, n)
	}
	for l in 1 ..< n {
		for i in 0 ..< n - l {
			j := i + l
			m[i][j] = 2147483647
			for k in i ..< j {
				cost := m[i][k] + m[k + 1][j] + dims[i] * dims[k + 1] * dims[j + 1]
				if cost < m[i][j] {
					m[i][j] = cost
					s[i][j] = k
				}
			}
		}
	}
	fmt.print("Dims  : [")
	for d, idx in dims {
		if idx > 0 {
			fmt.print(", ")
		}
		fmt.print(d)
	}
	fmt.println("]")
	sb: strings.Builder
	order(&sb, s, 0, n - 1)
	fmt.printfln("Order : %s", strings.to_string(sb))
	fmt.printfln("Cost  : %d\n", m[0][n - 1])
}

main :: proc() {
	for u in aux(4, 0) {
		fmt.println(u)
	}
	fmt.println()
	run([]int{5, 6, 3, 1})
	run([]int{1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2})
	run([]int{1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10})
}
