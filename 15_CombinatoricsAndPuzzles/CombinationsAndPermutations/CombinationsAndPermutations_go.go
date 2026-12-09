package main

import (
	"fmt"
	"math"
)

func perm(n, k float64) float64 {
	result := 1.0
	for i := 0.0; i < k; i++ {
		result *= n - i
	}
	return result
}

func comb(n, k float64) float64 {
	return perm(n, k) / perm(k, k)
}

func main() {
	const P float64 = 12.0
	const C float64 = 60.0
	for j := 1.0; j < P; j++ {
		fmt.Printf("P(%.0f,%.0f) = %.0f\n", P, j, math.Floor(perm(P, j)))
	}
	for k := 10.0; k < C; k += 10.0 {
		fmt.Printf("C(%.0f,%.0f) = %.0f\n", C, k, math.Floor(comb(C, k)))
	}
}
