// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The go.matrix package is replaced by the small Matrix type below; printing rounds each value to 6 decimals (D74).
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

type Matrix struct {
	rows, cols int
	v          [][]float64
}

func zeros(m, n int) *Matrix {
	a := &Matrix{m, n, make([][]float64, m)}
	for i := range a.v {
		a.v[i] = make([]float64, n)
	}
	return a
}

func eye(n int) *Matrix {
	a := zeros(n, n)
	for i := 0; i < n; i++ {
		a.v[i][i] = 1
	}
	return a
}

func fromRows(rows [][]float64) *Matrix {
	a := zeros(len(rows), len(rows[0]))
	for i, r := range rows {
		copy(a.v[i], r)
	}
	return a
}

func (a *Matrix) Rows() int               { return a.rows }
func (a *Matrix) Cols() int               { return a.cols }
func (a *Matrix) Get(i, j int) float64    { return a.v[i][j] }
func (a *Matrix) Set(i, j int, x float64) { a.v[i][j] = x }
func (a *Matrix) Scaled(s float64) *Matrix {
	c := zeros(a.rows, a.cols)
	for i := range a.v {
		for j := range a.v[i] {
			c.v[i][j] = a.v[i][j] * s
		}
	}
	return c
}

func (a *Matrix) TwoNorm() float64 {
	sum := 0.0
	for i := range a.v {
		for j := range a.v[i] {
			sum += a.v[i][j] * a.v[i][j]
		}
	}
	return math.Sqrt(sum)
}

func (a *Matrix) Transpose() *Matrix {
	t := zeros(a.cols, a.rows)
	for i := range a.v {
		for j := range a.v[i] {
			t.v[j][i] = a.v[i][j]
		}
	}
	return t
}

func (a *Matrix) Times(b *Matrix) *Matrix {
	c := zeros(a.rows, b.cols)
	for i := 0; i < a.rows; i++ {
		for j := 0; j < b.cols; j++ {
			for k := 0; k < a.cols; k++ {
				c.v[i][j] += a.v[i][k] * b.v[k][j]
			}
		}
	}
	return c
}

func sum(a, b *Matrix) *Matrix {
	c := zeros(a.rows, a.cols)
	for i := range a.v {
		for j := range a.v[i] {
			c.v[i][j] = a.v[i][j] + b.v[i][j]
		}
	}
	return c
}

func difference(a, b *Matrix) *Matrix {
	c := zeros(a.rows, a.cols)
	for i := range a.v {
		for j := range a.v[i] {
			c.v[i][j] = a.v[i][j] - b.v[i][j]
		}
	}
	return c
}

// getMatrix returns the m x n block of a starting at (i, j).
func (a *Matrix) getMatrix(i, j, m, n int) *Matrix {
	b := zeros(m, n)
	for r := 0; r < m; r++ {
		for c := 0; c < n; c++ {
			b.v[r][c] = a.v[i+r][j+c]
		}
	}
	return b
}

func (a *Matrix) setMatrix(i, j int, b *Matrix) {
	for r := 0; r < b.rows; r++ {
		for c := 0; c < b.cols; c++ {
			a.v[i+r][j+c] = b.v[r][c]
		}
	}
}

func sign(s float64) float64 {
	if s > 0 {
		return 1
	} else if s < 0 {
		return -1
	}
	return 0
}

func unitVector(n int) *Matrix {
	vec := zeros(n, 1)
	vec.Set(0, 0, 1)
	return vec
}

func householder(a *Matrix) *Matrix {
	m := a.Rows()
	s := sign(a.Get(0, 0))
	e := unitVector(m)
	u := sum(a, e.Scaled(a.TwoNorm()*s))
	v := u.Scaled(1 / u.Get(0, 0))
	prod := v.Transpose().Times(v)
	β := 2 / prod.Get(0, 0)

	prod = v.Times(v.Transpose())
	return difference(eye(m), prod.Scaled(β))
}

func qr(a *Matrix) (q, r *Matrix) {
	m := a.Rows()
	n := a.Cols()
	q = eye(m)

	last := n - 1
	if m == n {
		last--
	}
	for i := 0; i <= last; i++ {
		b := a.getMatrix(i, i, m-i, n-i)
		x := b.getMatrix(0, 0, m-i, 1)
		h := eye(m)
		h.setMatrix(i, i, householder(x))
		q = q.Times(h)
		a = h.Times(a)
	}
	return q, a
}

// fmtNum rounds to 6 decimals and prints like Python's repr (-0.0 as 0.0).
func fmtNum(x float64) string {
	s := strconv.FormatFloat(x, 'f', 6, 64)
	for strings.HasSuffix(s, "0") && !strings.HasSuffix(s, ".0") {
		s = s[:len(s)-1]
	}
	if s == "-0.0" {
		s = "0.0"
	}
	return s
}

func show(a *Matrix) {
	for i := 0; i < a.rows; i++ {
		parts := make([]string, a.cols)
		for j := 0; j < a.cols; j++ {
			parts[j] = fmtNum(a.v[i][j])
		}
		fmt.Println("[" + strings.Join(parts, " ") + "]")
	}
}

func main() {
	// task 1: show qr decomp of wp example
	a := fromRows([][]float64{
		{12, -51, 4},
		{6, 167, -68},
		{-4, 24, -41}})
	q, r := qr(a)
	fmt.Println("q:")
	show(q)
	fmt.Println("r:")
	show(r)

	// task 2: use qr decomp for polynomial regression example
	x := fromRows([][]float64{
		{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10}})
	y := fromRows([][]float64{
		{1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321}})
	fmt.Println("\npolyfit:")
	show(polyfit(x, y, 2).Transpose())
}

func polyfit(x, y *Matrix, n int) *Matrix {
	m := x.Cols()
	a := zeros(m, n+1)
	for i := 0; i < m; i++ {
		for j := 0; j <= n; j++ {
			a.Set(i, j, math.Pow(x.Get(0, i), float64(j)))
		}
	}
	return lsqr(a, y.Transpose())
}

func lsqr(a, b *Matrix) *Matrix {
	q, r := qr(a)
	n := r.Cols()
	prod := q.Transpose().Times(b)
	return solveUT(r.getMatrix(0, 0, n, n), prod.getMatrix(0, 0, n, 1))
}

func solveUT(r, b *Matrix) *Matrix {
	n := r.Cols()
	x := zeros(n, 1)
	for k := n - 1; k >= 0; k-- {
		sum := 0.
		for j := k + 1; j < n; j++ {
			sum += r.Get(k, j) * x.Get(j, 0)
		}
		x.Set(k, 0, (b.Get(k, 0)-sum)/r.Get(k, k))
	}
	return x
}
