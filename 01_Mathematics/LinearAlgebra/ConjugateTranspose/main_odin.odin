// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strings"

Cx :: struct {
	re, im: f64,
}

Matrix :: struct {
	rows, cols: int,
	e:          [9]Cx,
}

conjugate :: proc(c: Cx) -> Cx {
	return Cx{c.re, -c.im}
}

plus :: proc(a, b: Cx) -> Cx {
	return Cx{a.re + b.re, a.im + b.im}
}

times :: proc(a, b: Cx) -> Cx {
	return Cx{a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re}
}

at :: proc(m: Matrix, i, j: int) -> Cx {
	return m.e[i * m.cols + j]
}

set :: proc(m: ^Matrix, i, j: int, v: Cx) {
	m.e[i * m.cols + j] = v
}

conjugate_transpose :: proc(m: Matrix) -> Matrix {
	r := Matrix{rows = m.cols, cols = m.rows}
	for i in 0 ..< m.cols {
		for j in 0 ..< m.rows {
			set(&r, i, j, conjugate(at(m, j, i)))
		}
	}
	return r
}

mmul :: proc(a, b: Matrix) -> Matrix {
	r := Matrix{rows = a.rows, cols = b.cols}
	for i in 0 ..< a.rows {
		for j in 0 ..< b.cols {
			sum := Cx{0, 0}
			for k in 0 ..< a.cols {
				sum = plus(sum, times(at(a, i, k), at(b, k, j)))
			}
			set(&r, i, j, sum)
		}
	}
	return r
}

mi :: proc(n: int) -> Matrix {
	r := Matrix{rows = n, cols = n}
	for i in 0 ..< n {
		set(&r, i, i, Cx{1, 0})
	}
	return r
}

is_equal :: proc(a, b: Matrix) -> bool {
	if a.rows != b.rows || a.cols != b.cols {
		return false
	}
	for i in 0 ..< a.rows {
		for j in 0 ..< a.cols {
			x := at(a, i, j)
			y := at(b, i, j)
			if !(abs(x.re - y.re) < 1e-14 && abs(x.im - y.im) < 1e-14) {
				return false
			}
		}
	}
	return true
}

is_hermitian :: proc(m, ct: Matrix) -> bool {
	return is_equal(m, ct)
}

is_normal :: proc(m, ct: Matrix) -> bool {
	return is_equal(mmul(m, ct), mmul(ct, m))
}

is_unitary :: proc(m, ct: Matrix) -> bool {
	mct := mmul(m, ct)
	ctm := mmul(ct, m)
	return is_equal(mct, ctm) && is_equal(mct, mi(mct.rows))
}

yn :: proc(b: bool) -> string {
	return "True" if b else "False"
}

printm :: proc(comment: string, m: Matrix) {
	fmt.println(comment)
	fields: [9]string
	width := 0
	for i in 0 ..< m.rows {
		for j in 0 ..< m.cols {
			c := at(m, i, j)
			f := fmt.tprintf("%.6g%+.6gj", c.re, c.im)
			fields[i * m.cols + j] = f
			if len(f) > width {
				width = len(f)
			}
		}
	}
	for i in 0 ..< m.rows {
		sb: strings.Builder
		strings.builder_init(&sb)
		for j in 0 ..< m.cols {
			f := fields[i * m.cols + j]
			if j > 0 {
				strings.write_string(&sb, ", ")
			}
			for _ in len(f) ..< width {
				strings.write_byte(&sb, ' ')
			}
			strings.write_string(&sb, f)
		}
		fmt.println(strings.to_string(sb))
	}
}

main :: proc() {
	x := math.sqrt(f64(2.0)) / 2.0

	m1 := Matrix{rows = 2, cols = 2}
	set(&m1, 0, 0, Cx{3, 0})
	set(&m1, 0, 1, Cx{2, 1})
	set(&m1, 1, 0, Cx{2, -1})
	set(&m1, 1, 1, Cx{1, 0})

	m2 := Matrix{rows = 3, cols = 3}
	d2 := [9]f64{1, 1, 0, 0, 1, 1, 1, 0, 1}
	for i in 0 ..< 9 {
		m2.e[i] = Cx{d2[i], 0}
	}

	m3 := Matrix{rows = 3, cols = 3}
	set(&m3, 0, 0, Cx{x, 0})
	set(&m3, 0, 1, Cx{x, 0})
	set(&m3, 1, 0, Cx{0, -x})
	set(&m3, 1, 1, Cx{0, x})
	set(&m3, 2, 2, Cx{0, 1})

	mats := [3]Matrix{m1, m2, m3}
	for mat in mats {
		fmt.println()
		printm("Matrix:", mat)
		ct := conjugate_transpose(mat)
		printm("Its conjugate transpose:", ct)
		fmt.printfln("Hermitian? %s.", yn(is_hermitian(mat, ct)))
		fmt.printfln("Normal?    %s.", yn(is_normal(mat, ct)))
		fmt.printfln("Unitary?   %s.", yn(is_unitary(mat, ct)))
	}
}
