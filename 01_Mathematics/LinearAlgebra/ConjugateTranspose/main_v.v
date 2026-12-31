// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output of main_py.py. See ATTRIBUTION.md.
// Changed from the Rosetta Code code: the matrices are main_py.py's instead of the page's own examples; mat_eq compares within 1e-14 (not 1e-9) and
// unitary is tested on both products, as main_py.py does; the printing is main_py.py's "%g%+gj" (fmt_g, written here because V has no %g)
// with the fields right-aligned and its wording ("Hermitian? True."); a "classify" line per matrix became the three lines of main_py.py.
import math
import math.complex

type CMat = [][]complex.Complex

fn cx(re f64, im f64) complex.Complex {
	return complex.complex(re, im)
}

fn conjugate_transpose(m CMat) CMat {
	rows, cols := m.len, m[0].len
	mut r := [][]complex.Complex{len: cols, init: []complex.Complex{len: rows}}
	for i in 0 .. rows {
		for j in 0 .. cols {
			r[j][i] = m[i][j].conjugate()
		}
	}
	return r
}

fn mat_mul(a CMat, b CMat) CMat {
	n, k, m := a.len, b.len, b[0].len
	mut r := [][]complex.Complex{len: n, init: []complex.Complex{len: m}}
	for i in 0 .. n {
		for j in 0 .. m {
			mut s := cx(0, 0)
			for t in 0 .. k {
				s = s + a[i][t] * b[t][j]
			}
			r[i][j] = s
		}
	}
	return r
}

fn mat_eq(a CMat, b CMat) bool {
	if a.len != b.len || a[0].len != b[0].len {
		return false
	}
	for i in 0 .. a.len {
		for j in 0 .. a[i].len {
			if math.abs(a[i][j].re - b[i][j].re) >= 1e-14 || math.abs(a[i][j].im - b[i][j].im) >= 1e-14 {
				return false
			}
		}
	}
	return true
}

fn identity(n int) CMat {
	mut r := [][]complex.Complex{len: n, init: []complex.Complex{len: n}}
	for i in 0 .. n {
		for j in 0 .. n {
			r[i][j] = cx(if i == j { 1.0 } else { 0.0 }, 0)
		}
	}
	return r
}

// C printf "%g" (6 significant digits) for the values here; plus = always show a sign
fn fmt_g(x f64, plus bool) string {
	sign := if math.signbit(x) {
		'-'
	} else if plus {
		'+'
	} else {
		''
	}
	a := math.abs(x)
	if a == 0.0 {
		return sign + '0'
	}
	mut t := a
	mut e := 0
	for t >= 10.0 {
		t /= 10.0
		e++
	}
	for t < 1.0 {
		t *= 10.0
		e--
	}
	mut decimals := 5 - e
	if decimals < 0 {
		decimals = 0
	}
	mut p := 1.0
	for _ in 0 .. decimals {
		p *= 10.0
	}
	mut s := i64(math.round(a * p)).str()
	for s.len < decimals + 1 {
		s = '0' + s
	}
	mut body := s
	if decimals > 0 {
		body = s[..s.len - decimals] + '.' + s[s.len - decimals..]
		body = body.trim_right('0').trim_right('.')
	}
	return sign + body
}

fn show(comment string, m CMat) {
	println(comment)
	mut fields := [][]string{}
	mut width := 0
	for row in m {
		mut line := []string{}
		for c in row {
			f := fmt_g(c.re, false) + fmt_g(c.im, true) + 'j'
			line << f
			if f.len > width {
				width = f.len
			}
		}
		fields << line
	}
	for line in fields {
		mut parts := []string{}
		for f in line {
			parts << ' '.repeat(width - f.len) + f
		}
		println(parts.join(', '))
	}
}

fn yn(b bool) string {
	return if b { 'True' } else { 'False' }
}

fn classify(m CMat, ct CMat) {
	hermitian := mat_eq(m, ct)
	mct := mat_mul(m, ct)
	ctm := mat_mul(ct, m)
	normal := mat_eq(mct, ctm)
	ident := identity(m.len)
	unitary := mat_eq(mct, ctm) && mat_eq(mct, ident)
	println('Hermitian? ${yn(hermitian)}.')
	println('Normal?    ${yn(normal)}.')
	println('Unitary?   ${yn(unitary)}.')
}

fn main() {
	x := math.sqrt(2.0) / 2.0
	matrices := [
		[
			[cx(3, 0), cx(2, 1)],
			[cx(2, -1), cx(1, 0)],
		],
		[
			[cx(1, 0), cx(1, 0), cx(0, 0)],
			[cx(0, 0), cx(1, 0), cx(1, 0)],
			[cx(1, 0), cx(0, 0), cx(1, 0)],
		],
		[
			[cx(x, 0), cx(x, 0), cx(0, 0)],
			[cx(0, -x), cx(0, x), cx(0, 0)],
			[cx(0, 0), cx(0, 0), cx(0, 1)],
		],
	]
	for m in matrices {
		println('')
		show('Matrix:', m)
		ct := conjugate_transpose(m)
		show('Its conjugate transpose:', ct)
		classify(m, ct)
	}
}
