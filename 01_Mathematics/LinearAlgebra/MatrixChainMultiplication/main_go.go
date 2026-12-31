// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output (adds the parenthesization listing of main_py.py). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

// PrintMatrixChainOrder prints the optimal order for chain
// multiplying matrices.
// Matrix A[i] has dimensions dims[i-1]×dims[i].
func PrintMatrixChainOrder(dims []int) {
	n := len(dims) - 1
	m, s := newSquareMatrices(n)

	// m[i,j] will be minimum number of scalar multiplactions
	// needed to compute the matrix A[i]A[i+1]…A[j] = A[i…j].
	// Note, m[i,i] = zero (no cost).
	// s[i,j] will be the index of the subsequence split that
	// achieved minimal cost.
	for lenMinusOne := 1; lenMinusOne < n; lenMinusOne++ {
		for i := 0; i < n-lenMinusOne; i++ {
			j := i + lenMinusOne
			m[i][j] = -1
			for k := i; k < j; k++ {
				cost := m[i][k] + m[k+1][j] + dims[i]*dims[k+1]*dims[j+1]
				if m[i][j] < 0 || cost < m[i][j] {
					m[i][j] = cost
					s[i][j] = k
				}
			}
		}
	}

	// Format and print result.
	var subprint func(int, int) string
	subprint = func(i, j int) string {
		if i == j {
			return string(rune('A' + i))
		}
		k := s[i][j]
		return "(" + subprint(i, k) + subprint(k+1, j) + ")"
	}
	fmt.Println("Order :", subprint(0, n-1))
	fmt.Println("Cost  :", m[0][n-1])
}

func newSquareMatrices(n int) (m, s [][]int) {
	// Allocates two n×n matrices as slices of slices but
	// using only one [2n][]int and one [2n²]int backing array.
	m = make([][]int, 2*n)
	m, s = m[:n:n], m[n:]
	tmp := make([]int, 2*n*n)
	for i := range m {
		m[i], tmp = tmp[:n:n], tmp[n:]
	}
	for i := range s {
		s[i], tmp = tmp[:n:n], tmp[n:]
	}
	return m, s
}

// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
func aux(n, k int) []string {
	var r []string
	if n == 1 {
		r = append(r, fmt.Sprint(k))
	} else if n == 2 {
		r = append(r, fmt.Sprintf("[%d, %d]", k, k+1))
	} else {
		for i := 1; i < n; i++ {
			for _, u := range aux(i, k) {
				for _, v := range aux(n-i, k+i) {
					r = append(r, "["+u+", "+v+"]")
				}
			}
		}
	}
	return r
}

func main() {
	fmt.Println(strings.Join(aux(4, 0), "\n"))
	fmt.Println()
	cases := [...][]int{
		{5, 6, 3, 1},
		{1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2},
		{1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10},
	}
	for _, tc := range cases {
		strs := make([]string, len(tc))
		for i, v := range tc {
			strs[i] = fmt.Sprint(v)
		}
		fmt.Println("Dims  : [" + strings.Join(strs, ", ") + "]")
		PrintMatrixChainOrder(tc)
		fmt.Println()
	}
}
