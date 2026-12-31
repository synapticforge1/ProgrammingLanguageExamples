// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (the matrices and the "[%8.2f, ...]" rows of main_py.py). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

type Value float64
type Matrix [][]Value

func Multiply(m1, m2 Matrix) (m3 Matrix, ok bool) {
	rows, cols, extra := len(m1), len(m2[0]), len(m2)
	if len(m1[0]) != extra {
		return nil, false
	}
	m3 = make(Matrix, rows)
	for i := 0; i < rows; i++ {
		m3[i] = make([]Value, cols)
		for j := 0; j < cols; j++ {
			for k := 0; k < extra; k++ {
				m3[i][j] += m1[i][k] * m2[k][j]
			}
		}
	}
	return m3, true
}

func (m Matrix) String() string {
	rows := len(m)
	cols := len(m[0])
	var out []string
	for r := 0; r < rows; r++ {
		var cells []string
		for c := 0; c < cols; c++ {
			cells = append(cells, fmt.Sprintf("%8.2f", m[r][c]))
		}
		out = append(out, "["+strings.Join(cells, ", ")+"]")
	}
	return strings.Join(out, "\n")
}

func main() {
	A := Matrix{[]Value{-1, 1, 4},
		[]Value{6, -4, 2},
		[]Value{-3, 5, 0},
		[]Value{3, 7, -2}}
	B := Matrix{[]Value{-1, 1, 4, 8},
		[]Value{6, 9, 10, 2},
		[]Value{11, -4, 5, -3}}
	P, ok := Multiply(A, B)
	if !ok {
		panic("Invalid dimensions")
	}
	fmt.Println(P)
}
