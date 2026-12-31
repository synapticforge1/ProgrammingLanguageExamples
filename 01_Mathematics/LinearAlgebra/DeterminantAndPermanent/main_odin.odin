// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Whole-number results print with %.1f, as Python prints these floats.
package main

import "core:fmt"

Matrix :: [][]f64

Perms :: struct {
	p:     []int, // permutation
	q:     []int, // inverse permutation
	d:     []int, // direction = 1 or -1
	sign:  int,
	perms: [dynamic][]int,
	signs: [dynamic]int,
}

permute :: proc(t: ^Perms, k: int) {
	n := len(t.p)
	if k >= n {
		append(&t.perms, Perms_copy(t.p))
		append(&t.signs, t.sign)
		t.sign *= -1
		return
	}
	permute(t, k + 1)
	for _ in 0 ..< k {
		z := t.p[t.q[k] + t.d[k]]
		t.p[t.q[k]] = z
		t.p[t.q[k] + t.d[k]] = k
		t.q[z] = t.q[k]
		t.q[k] += t.d[k]
		permute(t, k + 1)
	}
	t.d[k] *= -1
}

Perms_copy :: proc(s: []int) -> []int {
	c := make([]int, len(s))
	copy(c, s)
	return c
}

johnson_trotter :: proc(n: int) -> Perms {
	t := Perms{p = make([]int, n), q = make([]int, n), d = make([]int, n), sign = 1}
	for i in 0 ..< n {
		t.p[i] = i
		t.q[i] = i
		t.d[i] = -1
	}
	permute(&t, 0)
	return t
}

determinant :: proc(m: Matrix) -> f64 {
	t := johnson_trotter(len(m))
	sum := 0.0
	for sigma, i in t.perms {
		prod := 1.0
		for s, j in sigma {
			prod *= m[j][s]
		}
		sum += f64(t.signs[i]) * prod
	}
	return sum
}

permanent :: proc(m: Matrix) -> f64 {
	t := johnson_trotter(len(m))
	sum := 0.0
	for sigma in t.perms {
		prod := 1.0
		for s, i in sigma {
			prod *= m[i][s]
		}
		sum += prod
	}
	return sum
}

main :: proc() {
	m1 := Matrix{{1}}
	m2 := Matrix{{1, 2}, {3, 4}}
	m3 := Matrix{{2, 9, 4}, {7, 5, 3}, {6, 1, 8}}
	m4 := Matrix{{1, 2, 3, 4}, {4, 5, 6, 7}, {7, 8, 9, 10}, {10, 11, 12, 13}}
	for m in ([]Matrix{m1, m2, m3, m4}) {
		fmt.printfln("m%d -> ", len(m))
		fmt.printfln("  determinant = %.1f", determinant(m))
		fmt.printfln("  permanent   = %.1f\n", permanent(m))
	}
}
