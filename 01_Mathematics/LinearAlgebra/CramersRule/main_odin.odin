// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strconv"
import "core:strings"

N :: 4
NPERM :: 24 // N!
Matrix :: [N][N]f64

// each value rounded to 14 significant digits (D74): scientific text with 13 digits after the point, read back;
// %v prints the shortest form, and a whole number gets ".0"
fmt14 :: proc(x: f64) -> string {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	s := fmt.tprintf("%v", v)
	if !strings.contains(s, ".") && !strings.contains(s, "e") {
		return fmt.tprintf("%s.0", s)
	}
	return s
}

// johnson_trotter: the state lives in a struct (Odin procedures cannot close over locals)
Perms :: struct {
	p:     [N]int, // permutation
	q:     [N]int, // inverse permutation
	d:     [N]int, // direction = 1 or -1
	sign:  int,
	count: int,
	perms: [NPERM][N]int,
	signs: [NPERM]int,
}

permute :: proc(s: ^Perms, k: int) {
	if k >= N {
		s.perms[s.count] = s.p
		s.signs[s.count] = s.sign
		s.count += 1
		s.sign *= -1
		return
	}
	permute(s, k + 1)
	for _ in 0 ..< k {
		idx := s.q[k] + s.d[k]
		z := s.p[idx]
		s.p[s.q[k]] = z
		s.p[idx] = k
		s.q[z] = s.q[k]
		s.q[k] = idx
		permute(s, k + 1)
	}
	s.d[k] *= -1
}

determinant :: proc(m: Matrix) -> f64 {
	jt: Perms
	for i in 0 ..< N {
		jt.p[i] = i
		jt.q[i] = i
		jt.d[i] = -1
	}
	jt.sign = 1
	permute(&jt, 0)
	sum := 0.0
	for i in 0 ..< jt.count {
		prod := 1.0
		for j in 0 ..< N {
			prod *= m[j][jt.perms[i][j]]
		}
		sum += f64(jt.signs[i]) * prod
	}
	return sum
}

cramer :: proc(m: Matrix, d: [N]f64) -> [N]f64 {
	divisor := determinant(m)
	v: [N]f64
	for i in 0 ..< N {
		num := m
		for j in 0 ..< N {
			num[j][i] = d[j]
		}
		v[i] = determinant(num) / divisor
	}
	return v
}

main :: proc() {
	m := Matrix{{2, -1, 5, 1}, {3, 2, 2, -6}, {1, 3, 3, -1}, {5, -2, -3, 3}}
	d := [N]f64{-3, -32, -47, 49}
	r := cramer(m, d)
	fmt.printf("w = %s, x = %s, y = %s, z = %s\n", fmt14(r[0]), fmt14(r[1]), fmt14(r[2]), fmt14(r[3]))
}
