// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (the Rosetta Code Go solution needs gonum, a third-party module, so this uses the one-sided Jacobi method of the Rosetta Code V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74). Go does not fuse multiply-adds on amd64.
package main

import (
	"fmt"
	"math"
	"sort"
	"strconv"
	"strings"
)

// 14 significant digits (an exact tie goes to the even digit), shortest form, ".0" on whole numbers
func f14(x float64) string {
	v, _ := strconv.ParseFloat(strconv.FormatFloat(x, 'e', 13, 64), 64)
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

func rowText(r []float64) string {
	parts := make([]string, len(r))
	for i, x := range r {
		parts[i] = f14(x)
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

func zeros(r, c int) [][]float64 {
	m := make([][]float64, r)
	for i := range m {
		m[i] = make([]float64, c)
	}
	return m
}

// a = u * diag(sigma) * vt
func svd(a [][]float64) ([][]float64, []float64, [][]float64) {
	m, n := len(a), len(a[0])
	w := zeros(m, n)
	for i := range a {
		copy(w[i], a[i])
	}
	v := zeros(n, n)
	for i := 0; i < n; i++ {
		v[i][i] = 1.0
	}
	for sweep := 0; sweep < 100; sweep++ {
		off := 0.0
		for p := 0; p < n-1; p++ {
			for q := p + 1; q < n; q++ {
				alpha, beta, gamma := 0.0, 0.0, 0.0
				for i := 0; i < m; i++ {
					alpha += w[i][p] * w[i][p]
					beta += w[i][q] * w[i][q]
					gamma += w[i][p] * w[i][q]
				}
				off = math.Max(off, math.Abs(gamma))
				if alpha == 0.0 || beta == 0.0 || math.Abs(gamma) <= 1e-14*math.Sqrt(alpha*beta) {
					continue
				}
				zeta := (beta - alpha) / (2.0 * gamma)
				t := math.Copysign(1.0/(math.Abs(zeta)+math.Sqrt(1.0+zeta*zeta)), zeta)
				c := 1.0 / math.Sqrt(1.0+t*t)
				s := c * t
				for i := 0; i < m; i++ {
					wp, wq := w[i][p], w[i][q]
					w[i][p] = c*wp - s*wq
					w[i][q] = s*wp + c*wq
				}
				for i := 0; i < n; i++ {
					vp, vq := v[i][p], v[i][q]
					v[i][p] = c*vp - s*vq
					v[i][q] = s*vp + c*vq
				}
			}
		}
		if off < 1e-13 {
			break
		}
	}
	sg := make([]float64, n)
	uu := zeros(m, n)
	for j := 0; j < n; j++ {
		norm := 0.0
		for i := 0; i < m; i++ {
			norm += w[i][j] * w[i][j]
		}
		sg[j] = math.Sqrt(norm)
		if sg[j] > 0.0 {
			for i := 0; i < m; i++ {
				uu[i][j] = w[i][j] / sg[j]
			}
		}
	}
	order := make([]int, n)
	for i := range order {
		order[i] = i
	}
	sort.SliceStable(order, func(x, y int) bool { return sg[order[x]] > sg[order[y]] })
	u := zeros(m, n)
	vt := zeros(n, n)
	sigma := make([]float64, n)
	for nj, oj := range order {
		sigma[nj] = sg[oj]
		for i := 0; i < m; i++ {
			u[i][nj] = uu[i][oj]
		}
		for i := 0; i < n; i++ {
			vt[nj][i] = v[i][oj]
		}
	}
	for j := 0; j < n; j++ {
		first := 0.0
		for i := 0; i < m; i++ {
			if math.Abs(u[i][j]) > 1e-9 {
				first = u[i][j]
				break
			}
		}
		if first < 0.0 {
			for i := 0; i < m; i++ {
				u[i][j] = -u[i][j]
			}
			for i := 0; i < n; i++ {
				vt[j][i] = -vt[j][i]
			}
		}
	}
	return u, sigma, vt
}

func main() {
	data := [][][]float64{
		{{3, 0}, {4, 5}},
		{{1, 2}, {4, 5}, {5, 3}},
	}
	for idx, a := range data {
		m, n := len(a), len(a[0])
		u, sigma, vt := svd(a)
		if idx > 0 {
			fmt.Println()
		}
		fmt.Printf("A (%d x %d):\n", m, n)
		for _, r := range a {
			fmt.Println(rowText(r))
		}
		fmt.Println("\nU Factor:")
		for _, r := range u {
			fmt.Println(rowText(r))
		}
		fmt.Println("\nSingular Values:")
		fmt.Println(rowText(sigma))
		fmt.Println("\nVT Factor:")
		for _, r := range vt {
			fmt.Println(rowText(r))
		}
		err := 0.0
		for i := 0; i < m; i++ {
			for j := 0; j < n; j++ {
				sum := 0.0
				for k := 0; k < n; k++ {
					sum += u[i][k] * sigma[k] * vt[k][j]
				}
				err = math.Max(err, math.Abs(sum-a[i][j]))
			}
		}
		ok := "no"
		if err < 1e-12 {
			ok = "yes"
		}
		fmt.Println("\nU * Sigma * VT reproduces A: " + ok)
	}
}
