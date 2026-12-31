// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (the 3x3 matrix and the output format of main_py.py). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strconv"
	"strings"
)

type row []float64
type matrix []row

func main() {
	m := matrix{
		{1, 2, 3},
		{4, 5, 6},
		{7, 8, 9},
	}
	printMatrix("Original", m)
	t := transpose(m)
	printMatrix("Transposed", t)
}

func printMatrix(label string, m matrix) {
	fmt.Println(label + ":")
	for _, s := range m {
		parts := make([]string, len(s))
		for i, e := range s {
			parts[i] = strconv.FormatFloat(e, 'g', -1, 64)
		}
		fmt.Println("  [" + strings.Join(parts, ", ") + "]")
	}
	fmt.Println()
}

func transpose(m matrix) matrix {
	r := make(matrix, len(m[0]))
	for x, _ := range r {
		r[x] = make(row, len(m))
	}
	for y, s := range m {
		for x, e := range s {
			r[x][y] = e
		}
	}
	return r
}
