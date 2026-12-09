package main

import (
	"fmt"
	"math"
)

func main() {
	test1 := [][]float64{
		{25, 15, -5},
		{15, 18, 0},
		{-5, 0, 11},
	}
	test2 := [][]float64{
		{18, 22, 54, 42},
		{22, 70, 86, 62},
		{54, 86, 174, 134},
		{42, 62, 134, 106},
	}
	chol1 := Cholesky(test1)
	chol2 := Cholesky(test2)
	fmt.Println("Test 1: ")
	Print(test1)
	fmt.Println()
	fmt.Println("Lower Cholesky 1: ")
	Print(chol1)
	fmt.Println()
	fmt.Println("Test 2: ")
	Print(test2)
	fmt.Println()
	fmt.Println("Lower Cholesky 2: ")
	Print(chol2)
}

func Print(a [][]float64) {
	for _, row := range a {
		for _, val := range row {
			fmt.Printf("%9.5f,", val)
		}
		fmt.Println()
	}
}

// Cholesky returns the lower Cholesky Factor, L, of input matrix A.
// Satisfies the equation: L*L^T = A.
func Cholesky(a [][]float64) [][]float64 {
	n := len(a)
	ret := make([][]float64, n)
	for i := range ret {
		ret[i] = make([]float64, n)
	}
	for r := 0; r < n; r++ {
		for c := 0; c <= r; c++ {
			if c == r {
				sum := 0.0
				for j := 0; j < c; j++ {
					sum += ret[c][j] * ret[c][j]
				}
				ret[c][c] = math.Sqrt(a[c][c] - sum)
			} else {
				sum := 0.0
				for j := 0; j < c; j++ {
					sum += ret[r][j] * ret[c][j]
				}
				ret[r][c] = 1.0 / ret[c][c] * (a[r][c] - sum)
			}
		}
	}
	return ret
}
