// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
package main

import "core:fmt"
import "core:strconv"
import "core:strings"

N :: 6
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

abs_f :: proc(x: f64) -> f64 {
	return -x if x < 0 else x
}

// Lower Upper Decomposition (in place); false for a singular matrix
ludcmp :: proc(a: ^Matrix, idx: ^[N]int) -> bool {
	vv: [N]f64 // Scaling information
	for i in 0 ..< N {
		max: f64 = 0
		for j in 0 ..< N {
			temp := abs_f(a[i][j])
			if temp > max {max = temp}
		}
		if max == 0 {return false} // Singular Matrix!
		vv[i] = 1 / max // Scaling
	}
	tiny :: 1e-20 // in case pivot element is zero
	for i := 0; ; i += 1 {
		for j in 0 ..< i {
			sum := a[j][i]
			for k in 0 ..< j {sum -= a[j][k] * a[k][i]}
			a[j][i] = sum
		}
		jmax := 0
		max: f64 = 0
		for j in i ..< N {
			sum := a[j][i]
			for k in 0 ..< i {sum -= a[j][k] * a[k][i]}
			a[j][i] = sum
			temp := vv[j] * abs_f(sum)
			if temp >= max {
				max = temp
				jmax = j
			}
		}
		if i <= jmax {
			for j in 0 ..< N {
				temp := a[jmax][j]
				a[jmax][j] = a[i][j]
				a[i][j] = temp
			}
			vv[jmax] = vv[i]
		}
		idx[i] = jmax
		if i == N - 1 {break}
		t := a[i][i]
		if t == 0 {
			t = tiny
			a[i][i] = t
		}
		t = 1 / t
		for j in i + 1 ..< N {a[j][i] *= t}
	}
	return true
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
lubksb :: proc(a: ^Matrix, idx: ^[N]int, b: ^[N]f64) {
	ii := -1
	for i in 0 ..< N {
		ix := idx[i]
		sum := b[ix]
		b[ix] = b[i]
		if ii > -1 {
			for j in ii ..< i {sum -= a[i][j] * b[j]}
		} else if sum != 0 {
			ii = i
		}
		b[i] = sum
	}
	for i := N - 1; i >= 0; i -= 1 {
		sum := b[i]
		for j in i + 1 ..< N {sum -= a[i][j] * b[j]}
		b[i] = sum / a[i][i]
	}
}

main :: proc() {
	a := Matrix{
		{1.00, 0.00, 0.00, 0.00, 0.00, 0.00},
		{1.00, 0.63, 0.39, 0.25, 0.16, 0.10},
		{1.00, 1.26, 1.58, 1.98, 2.49, 3.13},
		{1.00, 1.88, 3.55, 6.70, 12.62, 23.80},
		{1.00, 2.51, 6.32, 15.88, 39.90, 100.28},
		{1.00, 3.14, 9.87, 31.01, 97.41, 306.02},
	}
	b := [N]f64{-0.01, 0.61, 0.91, 0.99, 0.60, 0.02}
	idx: [N]int
	if !ludcmp(&a, &idx) {return}
	lubksb(&a, &idx, &b)
	fmt.printf("[%s, %s, %s, %s, %s, %s]\n", fmt14(b[0]), fmt14(b[1]), fmt14(b[2]), fmt14(b[3]), fmt14(b[4]), fmt14(b[5]))
}
