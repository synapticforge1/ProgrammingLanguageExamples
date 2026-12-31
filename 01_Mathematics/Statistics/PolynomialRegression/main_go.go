// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for a build without the go.matrix module (its QR is written out). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
)

var xGiven = []float64{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
var yGiven = []float64{1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321}
var degree = 2

func main() {
	m := len(yGiven)
	n := degree + 1
	x := zeros(m, n)
	for i := 0; i < m; i++ {
		ip := float64(1)
		for j := 0; j < n; j++ {
			x[i][j] = ip
			ip *= xGiven[i]
		}
	}

	q, r := QR(x)
	qty := make([]float64, n) // the first n elements of Q^T * y
	for i := range qty {
		for k := 0; k < m; k++ {
			qty[i] += q[k][i] * yGiven[k]
		}
	}
	c := make([]float64, n)
	for i := n - 1; i >= 0; i-- {
		c[i] = qty[i]
		for j := i + 1; j < n; j++ {
			c[i] -= c[j] * r[i][j]
		}
		c[i] /= r[i][i]
	}
	fmt.Printf("Coefficients (High to Low): [%.1f, %.1f, %.1f]\n", c[2], c[1], c[0])
	fmt.Printf("Equation: %.1fx^2 + %.1fx + %.1f\n", c[2], c[1], c[0])
}

func zeros(m, n int) [][]float64 {
	a := make([][]float64, m)
	for i := range a {
		a[i] = make([]float64, n)
	}
	return a
}

// QR returns Q (m x m, orthogonal) and R (m x n, upper triangular) with Q * R = a, by Householder reflections.
func QR(a [][]float64) (q, r [][]float64) {
	m, n := len(a), len(a[0])
	q, r = zeros(m, m), zeros(m, n)
	for i := range a {
		q[i][i] = 1
		copy(r[i], a[i])
	}
	for k := 0; k < n && k < m-1; k++ {
		// v is the vector the reflection I - 2*v*v^T / (v^T*v) is built from
		v := make([]float64, m)
		norm := 0.0
		for i := k; i < m; i++ {
			v[i] = r[i][k]
			norm += v[i] * v[i]
		}
		v[k] += math.Copysign(math.Sqrt(norm), v[k])
		vv := 0.0
		for _, e := range v {
			vv += e * e
		}
		if vv == 0 {
			continue
		}
		for j := 0; j < n; j++ { // R = H * R
			dot := 0.0
			for i := k; i < m; i++ {
				dot += v[i] * r[i][j]
			}
			for i := k; i < m; i++ {
				r[i][j] -= 2 * dot / vv * v[i]
			}
		}
		for i := 0; i < m; i++ { // Q = Q * H
			dot := 0.0
			for j := k; j < m; j++ {
				dot += q[i][j] * v[j]
			}
			for j := k; j < m; j++ {
				q[i][j] -= 2 * dot / vv * v[j]
			}
		}
	}
	return q, r
}
