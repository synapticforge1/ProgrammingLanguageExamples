// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (the Rosetta Code Go solution uses a different elimination, whose last digits differ, so every language follows main_py.py). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

// 14 significant digits (an exact tie goes to the even digit; D74), shortest form, ".0" on whole numbers
func f14(x float64) string {
	v, _ := strconv.ParseFloat(strconv.FormatFloat(x, 'e', 13, 64), 64)
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

// Lower Upper Decomposition (in place); nil for a singular matrix
func ludcmp(A [][]float64) []int {
	n := len(A)
	idx := make([]int, n) // Output vector with row permutations from partial pivoting
	vv := make([]float64, n) // Scaling information
	for i := 0; i < n; i++ {
		max := 0.0
		for j := 0; j < n; j++ {
			temp := math.Abs(A[i][j])
			if temp > max {
				max = temp
			}
		}
		if max == 0 {
			return nil // Singular Matrix!
		}
		vv[i] = 1 / max // Scaling
	}
	tiny := 1e-20 // in case pivot element is zero
	for i := 0; ; i++ {
		for j := 0; j < i; j++ {
			sum := A[j][i]
			for k := 0; k < j; k++ {
				// Note (Go on ARM, RISC-V): Go may fuse sum - a * b into one rounding step there, which changes the last digits;
				// the explicit float64(...) forces the same rounding as on x64.
				sum -= float64(A[j][k] * A[k][i])
			}
			A[j][i] = sum
		}
		jmax := 0
		max := 0.0
		for j := i; j < n; j++ {
			sum := A[j][i]
			for k := 0; k < i; k++ {
				sum -= float64(A[j][k] * A[k][i])
			}
			A[j][i] = sum
			temp := vv[j] * math.Abs(sum)
			if temp >= max {
				max = temp
				jmax = j
			}
		}
		if i <= jmax {
			for j := 0; j < n; j++ {
				A[jmax][j], A[i][j] = A[i][j], A[jmax][j]
			}
			vv[jmax] = vv[i]
		}
		idx[i] = jmax
		if i == n-1 {
			break
		}
		temp := A[i][i]
		if temp == 0 {
			temp = tiny
			A[i][i] = temp
		}
		temp = 1 / temp
		for j := i + 1; j < n; j++ {
			A[j][i] *= temp
		}
	}
	return idx
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
func lubksb(A [][]float64, idx []int, b []float64) {
	n := len(idx)
	ii := -1
	for i := 0; i < n; i++ {
		ix := idx[i]
		sum := b[ix]
		b[ix] = b[i]
		if ii > -1 {
			for j := ii; j < i; j++ {
				sum -= float64(A[i][j] * b[j])
			}
		} else if sum != 0 {
			ii = i
		}
		b[i] = sum
	}
	for i := n - 1; i >= 0; i-- {
		sum := b[i]
		for j := i + 1; j < n; j++ {
			sum -= float64(A[i][j] * b[j])
		}
		b[i] = sum / A[i][i]
	}
}

func main() {
	A := [][]float64{
		{1.00, 0.00, 0.00, 0.00, 0.00, 0.00},
		{1.00, 0.63, 0.39, 0.25, 0.16, 0.10},
		{1.00, 1.26, 1.58, 1.98, 2.49, 3.13},
		{1.00, 1.88, 3.55, 6.70, 12.62, 23.80},
		{1.00, 2.51, 6.32, 15.88, 39.90, 100.28},
		{1.00, 3.14, 9.87, 31.01, 97.41, 306.02},
	}
	b := []float64{-0.01, 0.61, 0.91, 0.99, 0.60, 0.02}
	idx := ludcmp(A)
	if idx == nil {
		return
	}
	lubksb(A, idx, b)
	parts := make([]string, len(b))
	for i, x := range b {
		parts[i] = f14(x)
	}
	fmt.Println("[" + strings.Join(parts, ", ") + "]")
}
