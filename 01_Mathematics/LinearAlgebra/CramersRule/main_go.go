// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Transliterated from main_py.py (the Rosetta Code Go solution needs the gonum or go.matrix package, which this collection does not install). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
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

func johnsonTrotter(n int) ([][]int, []int) {
	p := make([]int, n) // permutation
	q := make([]int, n) // inverse permutation
	d := make([]int, n) // direction = 1 or -1
	for i := 0; i < n; i++ {
		p[i], q[i], d[i] = i, i, -1
	}
	sign := 1
	var perms [][]int
	var signs []int

	var permute func(k int)
	permute = func(k int) {
		if k >= n {
			perms = append(perms, append([]int(nil), p...))
			signs = append(signs, sign)
			sign *= -1
			return
		}
		permute(k + 1)
		for i := 0; i < k; i++ {
			z := p[q[k]+d[k]]
			p[q[k]] = z
			p[q[k]+d[k]] = k
			q[z] = q[k]
			q[k] += d[k]
			permute(k + 1)
		}
		d[k] *= -1
	}

	permute(0)
	return perms, signs
}

func determinant(m [][]float64) float64 {
	sigmas, signs := johnsonTrotter(len(m))
	sum := 0.0
	for i, sigma := range sigmas {
		prod := 1.0
		for j, s := range sigma {
			prod *= m[j][s]
		}
		sum += float64(signs[i]) * prod
	}
	return sum
}

func cramer(m [][]float64, d []float64) []float64 {
	divisor := determinant(m)
	n := len(m)
	numerators := make([][][]float64, n)
	for i := range numerators {
		numerators[i] = make([][]float64, n)
		for j := range numerators[i] {
			numerators[i][j] = append([]float64(nil), m[j]...)
		}
	}
	v := make([]float64, n)
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			numerators[i][j][i] = d[j]
		}
	}
	for i := 0; i < n; i++ {
		v[i] = determinant(numerators[i]) / divisor
	}
	return v
}

func main() {
	m := [][]float64{
		{2, -1, 5, 1},
		{3, 2, 2, -6},
		{1, 3, 3, -1},
		{5, -2, -3, 3},
	}
	d := []float64{-3, -32, -47, 49}
	r := cramer(m, d)
	fmt.Printf("w = %s, x = %s, y = %s, z = %s\n", f14(r[0]), f14(r[1]), f14(r[2]), f14(r[3]))
}
