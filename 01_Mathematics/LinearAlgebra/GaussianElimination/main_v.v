// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (the Rosetta Code V solution uses a different elimination on a different 3x3 system, so every language follows main_py.py). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
// Note (ARM): the C compiler may fuse a * b + c into one rounding step, which changes digits printed here;
// `v -cflags -ffp-contract=off` turns that off. x64 builds do not fuse by default.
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

fn abs(x f64) f64 {
	return if x < 0 { -x } else { x }
}

// Lower Upper Decomposition (in place); an empty result for a singular matrix
fn ludcmp(mut a [][]f64) []int {
	n := a.len
	mut idx := []int{len: n} // Output vector with row permutations from partial pivoting
	mut vv := []f64{len: n} // Scaling information
	for i in 0 .. n {
		mut max := 0.0
		for j in 0 .. n {
			temp := abs(a[i][j])
			if temp > max {
				max = temp
			}
		}
		if max == 0 {
			return []int{} // Singular Matrix!
		}
		vv[i] = 1 / max // Scaling
	}
	tiny := 1e-20 // in case pivot element is zero
	mut i := 0
	for {
		for j in 0 .. i {
			mut sum := a[j][i]
			for k in 0 .. j {
				sum -= a[j][k] * a[k][i]
			}
			a[j][i] = sum
		}
		mut jmax := 0
		mut max := 0.0
		for j in i .. n {
			mut sum := a[j][i]
			for k in 0 .. i {
				sum -= a[j][k] * a[k][i]
			}
			a[j][i] = sum
			temp := vv[j] * abs(sum)
			if temp >= max {
				max = temp
				jmax = j
			}
		}
		if i <= jmax {
			for j in 0 .. n {
				temp := a[jmax][j]
				a[jmax][j] = a[i][j]
				a[i][j] = temp
			}
			vv[jmax] = vv[i]
		}
		idx[i] = jmax
		if i == n - 1 {
			break
		}
		mut temp := a[i][i]
		if temp == 0 {
			temp = tiny
			a[i][i] = temp
		}
		temp = 1 / temp
		for j in i + 1 .. n {
			a[j][i] *= temp
		}
		i++
	}
	return idx
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
fn lubksb(a [][]f64, idx []int, mut b []f64) {
	n := idx.len
	mut ii := -1
	for i in 0 .. n {
		ix := idx[i]
		mut sum := b[ix]
		b[ix] = b[i]
		if ii > -1 {
			for j in ii .. i {
				sum -= a[i][j] * b[j]
			}
		} else if sum != 0 {
			ii = i
		}
		b[i] = sum
	}
	for i := n - 1; i >= 0; i-- {
		mut sum := b[i]
		for j in i + 1 .. n {
			sum -= a[i][j] * b[j]
		}
		b[i] = sum / a[i][i]
	}
}

fn main() {
	mut a := [
		[1.00, 0.00, 0.00, 0.00, 0.00, 0.00],
		[1.00, 0.63, 0.39, 0.25, 0.16, 0.10],
		[1.00, 1.26, 1.58, 1.98, 2.49, 3.13],
		[1.00, 1.88, 3.55, 6.70, 12.62, 23.80],
		[1.00, 2.51, 6.32, 15.88, 39.90, 100.28],
		[1.00, 3.14, 9.87, 31.01, 97.41, 306.02],
	]
	mut b := [-0.01, 0.61, 0.91, 0.99, 0.60, 0.02]
	idx := ludcmp(mut a)
	if idx.len == 0 {
		return
	}
	lubksb(a, idx, mut b)
	println('[' + b.map(fmt(it)).join(', ') + ']')
}
