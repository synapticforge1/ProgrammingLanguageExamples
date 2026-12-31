// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py's table: normalization keeps the sign by subtracting a full turn instead of math.mod, each value rounded to 4 decimals). See ATTRIBUTION.md.
import math

fn norm(a f64, n f64) f64 {
	mut x := a
	for x <= -n {
		x += n
	}
	for x >= n {
		x -= n
	}
	return x
}

fn d2d(d f64) f64 { return norm(d, 360) }
fn g2g(g f64) f64 { return norm(g, 400) }
fn m2m(m f64) f64 { return norm(m, 6400) }
fn r2r(r f64) f64 { return norm(r, 2*math.pi) }
fn d2g(d f64) f64 { return d2d(d) * 400 / 360 }
fn d2m(d f64) f64 { return d2d(d) * 6400 / 360 }
fn d2r(d f64) f64 { return d2d(d) * math.pi / 180 }
fn g2d(g f64) f64 { return g2g(g) * 360 / 400 }
fn g2m(g f64) f64 { return g2g(g) * 6400 / 400 }
fn g2r(g f64) f64 { return g2g(g) * math.pi / 200 }
fn m2d(m f64) f64 { return m2m(m) * 360 / 6400 }
fn m2g(m f64) f64 { return m2m(m) * 400 / 6400 }
fn m2r(m f64) f64 { return m2m(m) * math.pi / 3200 }
fn r2d(r f64) f64 { return r2r(r) * 180 / math.pi }
fn r2g(r f64) f64 { return r2r(r) * 200 / math.pi }
fn r2m(r f64) f64 { return r2r(r) * 3200 / math.pi }
fn same(a f64) f64 { return a }

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
fn fmt(x f64) string {
	a := math.abs(x)
	p := a * 10000.0
	c := 134217729.0 * a
	ah := c - (c - a)
	al := a - ah
	e := (ah * 10000.0 - p) + al * 10000.0
	r := math.floor(p)
	t := (p - r) - 0.5
	mut n := i64(r)
	if t > 0 || (t == 0 && e > 0) {
		n++
	} else if t == 0 && e == 0 && n % 2 == 1 {
		n++
	}
	mut frac := (10000 + n % 10000).str()[1..]
	for frac.len > 1 && frac.ends_with('0') {
		frac = frac[..frac.len - 1]
	}
	sign := if x < 0 { '-' } else { '' }
	return '${sign}${n / 10000}.${frac}'
}

fn pad(s string) string {
	if s.len >= 16 {
		return s
	}
	return s + ' '.repeat(16 - s.len)
}

fn main() {
	angles := [-2.0, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000]
	names := ['Degrees', 'Gradians', 'Mils', 'Radians']
	normal := [d2d, g2g, m2m, r2r]
	convert := [
		[same, d2g, d2m, d2r],
		[g2d, same, g2m, g2r],
		[m2d, m2g, same, m2r],
		[r2d, r2g, r2m, same],
	]
	println(pad('Angle') + pad('Normalized') + pad('Unit') + pad('Degrees') + pad('Gradians') + pad('Mils') + 'Radians')
	for angle in angles {
		for i in 0 .. 4 {
			n := normal[i](angle)
			mut line := pad(fmt(angle)) + pad(fmt(n)) + pad(names[i])
			for j in 0 .. 4 {
				s := fmt(convert[i][j](n))
				line += if j < 3 { pad(s) } else { s }
			}
			println(line)
		}
	}
}
