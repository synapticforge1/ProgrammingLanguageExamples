// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func main() {
	fmt.Print("\nIdentity_Matrix_n5: \n\n")
	for _, row := range I(5) {
		cells := make([]string, len(row))
		for i, v := range row {
			cells[i] = strconv.FormatFloat(v, 'f', -1, 64)
		}
		fmt.Println("[" + strings.Join(cells, ", ") + "]")
	}
}

func I(n int) [][]float64 {
	m := make([][]float64, n)
	for i := 0; i < n; i++ {
		a := make([]float64, n)
		a[i] = 1
		m[i] = a
	}
	return m
}
