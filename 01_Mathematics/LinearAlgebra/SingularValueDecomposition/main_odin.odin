// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One-sided Jacobi method, needs m >= n (at most 4 x 4 here). Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74).
package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

Mat :: [4][4]f64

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

print_row :: proc(r: []f64) {
	fmt.print("[")
	for x, j in r {
		if j > 0 {fmt.print(", ")}
		fmt.print(fmt14(x))
	}
	fmt.println("]")
}

// a = u * diag(sigma) * vt
svd :: proc(m, n: int, a: Mat, u: ^Mat, sigma: ^[4]f64, vt: ^Mat) {
	w := a
	v: Mat
	for i in 0 ..< n {v[i][i] = 1.0}
	for sweep in 0 ..< 100 {
		off := 0.0
		for p in 0 ..< n - 1 {
			for q in p + 1 ..< n {
				alpha, beta, gamma := 0.0, 0.0, 0.0
				for i in 0 ..< m {
					alpha += w[i][p] * w[i][p]
					beta += w[i][q] * w[i][q]
					gamma += w[i][p] * w[i][q]
				}
				off = max(off, abs(gamma))
				if alpha == 0.0 || beta == 0.0 || abs(gamma) <= 1e-14 * math.sqrt(alpha * beta) {continue}
				zeta := (beta - alpha) / (2.0 * gamma)
				t := math.copy_sign(1.0 / (abs(zeta) + math.sqrt(1.0 + zeta * zeta)), zeta)
				c := 1.0 / math.sqrt(1.0 + t * t)
				s := c * t
				for i in 0 ..< m {
					wp, wq := w[i][p], w[i][q]
					w[i][p] = c * wp - s * wq
					w[i][q] = s * wp + c * wq
				}
				for i in 0 ..< n {
					vp, vq := v[i][p], v[i][q]
					v[i][p] = c * vp - s * vq
					v[i][q] = s * vp + c * vq
				}
			}
		}
		if off < 1e-13 {break}
	}
	sg: [4]f64
	uu: Mat
	for j in 0 ..< n {
		norm := 0.0
		for i in 0 ..< m {norm += w[i][j] * w[i][j]}
		sg[j] = math.sqrt(norm)
		if sg[j] > 0.0 {
			for i in 0 ..< m {uu[i][j] = w[i][j] / sg[j]}
		}
	}
	// order of the columns by singular value, descending (insertion sort, stable)
	order: [4]int
	for j in 0 ..< n {
		k := j
		for k > 0 && sg[order[k - 1]] < sg[j] {
			order[k] = order[k - 1]
			k -= 1
		}
		order[k] = j
	}
	for nj in 0 ..< n {
		oj := order[nj]
		sigma[nj] = sg[oj]
		for i in 0 ..< m {u[i][nj] = uu[i][oj]}
		for i in 0 ..< n {vt[nj][i] = v[i][oj]}
	}
	for j in 0 ..< n {
		first := 0.0
		for i in 0 ..< m {
			if abs(u[i][j]) > 1e-9 {
				first = u[i][j]
				break
			}
		}
		if first < 0.0 {
			for i in 0 ..< m {u[i][j] = -u[i][j]}
			for i in 0 ..< n {vt[j][i] = -vt[j][i]}
		}
	}
}

main :: proc() {
	dims := [2][2]int{{2, 2}, {3, 2}}
	data: [2]Mat
	data[0][0] = {3, 0, 0, 0}
	data[0][1] = {4, 5, 0, 0}
	data[1][0] = {1, 2, 0, 0}
	data[1][1] = {4, 5, 0, 0}
	data[1][2] = {5, 3, 0, 0}
	for idx in 0 ..< 2 {
		m, n := dims[idx][0], dims[idx][1]
		a := data[idx]
		u, vt: Mat
		sigma: [4]f64
		svd(m, n, a, &u, &sigma, &vt)
		if idx > 0 {fmt.println()}
		fmt.printfln("A (%d x %d):", m, n)
		for i in 0 ..< m {print_row(a[i][:n])}
		fmt.println("\nU Factor:")
		for i in 0 ..< m {print_row(u[i][:n])}
		fmt.println("\nSingular Values:")
		print_row(sigma[:n])
		fmt.println("\nVT Factor:")
		for i in 0 ..< n {print_row(vt[i][:n])}
		err := 0.0
		for i in 0 ..< m {
			for j in 0 ..< n {
				sum := 0.0
				for k in 0 ..< n {sum += u[i][k] * sigma[k] * vt[k][j]}
				err = max(err, abs(sum - a[i][j]))
			}
		}
		fmt.printfln("\nU * Sigma * VT reproduces A: %s", "yes" if err < 1e-12 else "no")
	}
}
