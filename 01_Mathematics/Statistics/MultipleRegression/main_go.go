// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// This is the second RC solution; its go.matrix package is replaced by the small DenseMatrix type below, and QR uses
// Householder reflections.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
package main

import (
	"errors"
	"fmt"
	"math"
)

type DenseMatrix struct {
	rows, cols int
	elements   []float64
}

func Zeros(rows, cols int) *DenseMatrix {
	return &DenseMatrix{rows, cols, make([]float64, rows*cols)}
}

func MakeDenseMatrix(elements []float64, rows, cols int) *DenseMatrix {
	return &DenseMatrix{rows, cols, elements}
}

func (a *DenseMatrix) Cols() int               { return a.cols }
func (a *DenseMatrix) Get(i, j int) float64    { return a.elements[i*a.cols+j] }
func (a *DenseMatrix) Set(i, j int, v float64) { a.elements[i*a.cols+j] = v }

func (a *DenseMatrix) Transpose() *DenseMatrix {
	t := Zeros(a.cols, a.rows)
	for i := 0; i < a.rows; i++ {
		for j := 0; j < a.cols; j++ {
			t.Set(j, i, a.Get(i, j))
		}
	}
	return t
}

func (a *DenseMatrix) Times(b *DenseMatrix) (*DenseMatrix, error) {
	if a.cols != b.rows {
		return nil, errors.New("dimensions do not match")
	}
	c := Zeros(a.rows, b.cols)
	for i := 0; i < a.rows; i++ {
		for j := 0; j < b.cols; j++ {
			sum := 0.0
			for k := 0; k < a.cols; k++ {
				sum += a.Get(i, k) * b.Get(k, j)
			}
			c.Set(i, j, sum)
		}
	}
	return c, nil
}

// reflect subtracts 2 * v * (v' * column j) / (v' * v) from every column of a
func (a *DenseMatrix) reflect(v []float64, vv float64) {
	for j := 0; j < a.cols; j++ {
		dot := 0.0
		for i := 0; i < a.rows; i++ {
			dot += v[i] * a.Get(i, j)
		}
		for i := 0; i < a.rows; i++ {
			a.Set(i, j, a.Get(i, j)-2*dot/vv*v[i])
		}
	}
}

// QR returns the orthogonal m x m matrix q and the upper triangular m x n matrix r with q * r = a
func (a *DenseMatrix) QR() (q, r *DenseMatrix) {
	m, n := a.rows, a.cols
	r = MakeDenseMatrix(append([]float64(nil), a.elements...), m, n)
	qt := Zeros(m, m)
	for i := 0; i < m; i++ {
		qt.Set(i, i, 1)
	}
	for k := 0; k < n && k < m-1; k++ {
		v := make([]float64, m)
		norm := 0.0
		for i := k; i < m; i++ {
			v[i] = r.Get(i, k)
			norm += v[i] * v[i]
		}
		if norm == 0 {
			continue
		}
		v[k] += math.Copysign(math.Sqrt(norm), v[k])
		vv := 0.0
		for i := k; i < m; i++ {
			vv += v[i] * v[i]
		}
		r.reflect(v, vv)
		qt.reflect(v, vv)
	}
	return qt.Transpose(), r
}

func givens() (x, y *DenseMatrix) {
	height := []float64{1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63,
		1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83}
	weight := []float64{52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93,
		61.29, 63.11, 64.47, 66.28, 68.10, 69.92, 72.19, 74.46}
	m := len(height)
	n := 3
	y = MakeDenseMatrix(weight, m, 1)
	x = Zeros(m, n)
	for i := 0; i < m; i++ {
		ip := float64(1)
		for j := 0; j < n; j++ {
			x.Set(i, j, ip)
			ip *= height[i]
		}
	}
	return
}

func main() {
	x, y := givens()
	n := x.Cols()
	q, r := x.QR()
	qty, err := q.Transpose().Times(y)
	if err != nil {
		fmt.Println(err)
		return
	}
	c := make([]float64, n)
	for i := n - 1; i >= 0; i-- {
		c[i] = qty.Get(i, 0)
		for j := i + 1; j < n; j++ {
			c[i] -= c[j] * r.Get(i, j)
		}
		c[i] /= r.Get(i, i)
	}
	fmt.Printf("%.4f\n", c)
}
