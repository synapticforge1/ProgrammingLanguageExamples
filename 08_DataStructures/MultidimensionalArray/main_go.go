// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (the Rosetta Code Go solution shows the 4-D array task, which the shared output does not cover). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strconv"
	"strings"
)

// A 2-D array kept in one flat slice; fortran selects column-major (order='F') storage.
type Matrix struct {
	data       []int
	rows, cols int
	fortran    bool
}

func (m Matrix) get(i, j int) int {
	if m.fortran {
		return m.data[j*m.rows+i]
	}
	return m.data[i*m.cols+j]
}

func formatVec(v []int) string {
	parts := make([]string, len(v))
	for k, x := range v {
		parts[k] = strconv.Itoa(x)
	}
	return "[" + strings.Join(parts, " ") + "]"
}

func printMatrix(name string, m Matrix) {
	fmt.Printf("%s:\n", name)
	for i := 0; i < m.rows; i++ {
		row := []int{}
		for j := 0; j < m.cols; j++ {
			row = append(row, m.get(i, j))
		}
		open, closing := " ", ""
		if i == 0 {
			open = "["
		}
		if i == m.rows-1 {
			closing = "]"
		}
		fmt.Println(open + formatVec(row) + closing)
	}
	fmt.Println()
}

// a.reshape(-1): row by row (C order)
func reshape(m Matrix) []int {
	out := []int{}
	for i := 0; i < m.rows; i++ {
		for j := 0; j < m.cols; j++ {
			out = append(out, m.get(i, j))
		}
	}
	return out
}

// a.reshape(-1, order='F'): column by column
func reshapeOrderF(m Matrix) []int {
	out := []int{}
	for j := 0; j < m.cols; j++ {
		for i := 0; i < m.rows; i++ {
			out = append(out, m.get(i, j))
		}
	}
	return out
}

func main() {
	a := Matrix{[]int{1, 2, 3, 4}, 2, 2, false} // stored 1 2 3 4, row-major
	b := Matrix{[]int{1, 3, 2, 4}, 2, 2, true}  // same values, stored column-major

	printMatrix("a", a)
	printMatrix("b", b)
	fmt.Printf("reshaped a:\n%s\n\n", formatVec(reshape(a)))
	fmt.Printf("reshaped b:\n%s\n\n", formatVec(reshape(b)))
	fmt.Printf("reshaped b order a:\n%s\n", formatVec(reshapeOrderF(b)))
}
