// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Transliterated from main_py.py (the Rosetta Code V solution solves a different 3x3 system, not this task's 4x4 data). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

// each value rounded to 14 significant digits (D74): the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up); ".0" on a whole number
fn fmt(x f64) string {
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.14g', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	if !s.contains('.') && !s.contains('e') {
		return s + '.0'
	}
	return s
}

struct Perms {
mut:
	p     []int // permutation
	q     []int // inverse permutation
	d     []int // direction = 1 or -1
	sign  int
	perms [][]int
	signs []int
}

fn (mut s Perms) permute(k int) {
	n := s.p.len
	if k >= n {
		s.perms << s.p.clone()
		s.signs << s.sign
		s.sign *= -1
		return
	}
	s.permute(k + 1)
	for _ in 0 .. k {
		z := s.p[s.q[k] + s.d[k]]
		s.p[s.q[k]] = z
		s.p[s.q[k] + s.d[k]] = k
		s.q[z] = s.q[k]
		s.q[k] += s.d[k]
		s.permute(k + 1)
	}
	s.d[k] *= -1
}

fn johnson_trotter(n int) ([][]int, []int) {
	mut s := Perms{
		p: []int{len: n, init: index}
		q: []int{len: n, init: index}
		d: []int{len: n, init: -1}
		sign: 1
	}
	s.permute(0)
	return s.perms, s.signs
}

fn determinant(m [][]f64) f64 {
	sigmas, signs := johnson_trotter(m.len)
	mut sum := 0.0
	for i, sigma in sigmas {
		mut prod := 1.0
		for j, s in sigma {
			prod *= m[j][s]
		}
		sum += f64(signs[i]) * prod
	}
	return sum
}

fn cramer(m [][]f64, d []f64) []f64 {
	divisor := determinant(m)
	n := m.len
	mut numerators := [][][]f64{}
	for _ in 0 .. n {
		numerators << m.map(it.clone())
	}
	mut v := []f64{len: n}
	for i in 0 .. n {
		for j in 0 .. n {
			numerators[i][j][i] = d[j]
		}
	}
	for i in 0 .. n {
		v[i] = determinant(numerators[i]) / divisor
	}
	return v
}

fn main() {
	m := [[2.0, -1.0, 5.0, 1.0], [3.0, 2.0, 2.0, -6.0], [1.0, 3.0, 3.0, -1.0], [5.0, -2.0, -3.0, 3.0]]
	d := [-3.0, -32.0, -47.0, 49.0]
	r := cramer(m, d)
	println('w = ${fmt(r[0])}, x = ${fmt(r[1])}, y = ${fmt(r[2])}, z = ${fmt(r[3])}')
}
