// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strings"

Mat :: struct {
	r, c: int,
	d:    []f64,
}

zeros :: proc(r, c: int) -> Mat {
	return Mat{r, c, make([]f64, r * c)}
}

at :: proc(m: Mat, i, j: int) -> f64 {
	return m.d[i * m.c + j]
}

set :: proc(m: Mat, i, j: int, v: f64) {
	m.d[i * m.c + j] = v
}

eye :: proc(n: int) -> Mat {
	a := zeros(n, n)
	for i in 0 ..< n {
		set(a, i, i, 1.0)
	}
	return a
}

matmul :: proc(a, b: Mat) -> Mat {
	c := zeros(a.r, b.c)
	for i in 0 ..< a.r {
		for j in 0 ..< b.c {
			for k in 0 ..< b.r {
				set(c, i, j, at(c, i, j) + at(a, i, k) * at(b, k, j))
			}
		}
	}
	return c
}

// H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
make_householder :: proc(a: []f64) -> Mat {
	s := 0.0
	for x in a {
		s += x * x
	}
	norm := math.sqrt(s)
	d := a[0] + (norm if a[0] >= 0 else -norm)
	v := make([]f64, len(a))
	for x, i in a {
		v[i] = x / d
	}
	v[0] = 1.0
	vv := 0.0
	for x in v {
		vv += x * x
	}
	h := eye(len(a))
	for i in 0 ..< len(a) {
		for j in 0 ..< len(a) {
			set(h, i, j, at(h, i, j) - (2 / vv) * v[i] * v[j])
		}
	}
	return h
}

qr :: proc(a0: Mat) -> (q: Mat, r: Mat) {
	m := a0.r
	n := a0.c
	a := a0
	q = eye(m)
	iters := n - 1 if m == n else n
	for i in 0 ..< iters {
		h := eye(m)
		col := make([]f64, m - i)
		for k in 0 ..< m - i {
			col[k] = at(a, i + k, i)
		}
		sub := make_householder(col)
		for rr in 0 ..< m - i {
			for cc in 0 ..< m - i {
				set(h, i + rr, i + cc, at(sub, rr, cc))
			}
		}
		q = matmul(q, h)
		a = matmul(h, a)
	}
	return q, a
}

polyfit :: proc(x, y: []f64, n: int) -> []f64 {
	a := zeros(len(x), n + 1)
	for i in 0 ..< len(x) {
		p := 1.0
		for j in 0 ..= n {
			set(a, i, j, p)
			p *= x[i]
		}
	}
	q, r := qr(a)
	nn := r.c
	qtb := make([]f64, nn)
	for i in 0 ..< nn {
		s := 0.0
		for k in 0 ..< q.r {
			s += at(q, k, i) * y[k]
		}
		qtb[i] = s
	}
	sol := make([]f64, nn)
	for i := nn - 1; i >= 0; i -= 1 {
		s := 0.0
		for j in i + 1 ..< nn {
			s += at(r, i, j) * sol[j]
		}
		sol[i] = (qtb[i] - s) / at(r, i, i)
	}
	return sol
}

// Python repr of round(x, 6); -0.0 shows as 0.0
fmt_num :: proc(x: f64) -> string {
	s := fmt.tprintf("%.6f", x)
	for strings.has_suffix(s, "0") && !strings.has_suffix(s, ".0") {
		s = s[:len(s) - 1]
	}
	return "0.0" if s == "-0.0" else s
}

show_row :: proc(row: []f64) {
	fmt.print("[")
	for v, j in row {
		if j > 0 {
			fmt.print(" ")
		}
		fmt.print(fmt_num(v))
	}
	fmt.println("]")
}

show :: proc(m: Mat) {
	for i in 0 ..< m.r {
		show_row(m.d[i * m.c:(i + 1) * m.c])
	}
}

main :: proc() {
	a := zeros(3, 3)
	data := [9]f64{12, -51, 4, 6, 167, -68, -4, 24, -41}
	for v, i in data {
		a.d[i] = v
	}
	q, r := qr(a)
	fmt.println("q:")
	show(q)
	fmt.println("r:")
	show(r)

	x := []f64{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
	y := []f64{1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321}
	fmt.println("\npolyfit:")
	show_row(polyfit(x, y, 2))
}
