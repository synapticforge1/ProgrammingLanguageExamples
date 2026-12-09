package main

import (
	"fmt"
)

func centroid(pts [][]float64) {
	n := len(pts)
	if n == 0 {
		return
	}
	d := len(pts[0])
	ctr := make([]float64, d)
	for j := 0; j < d; j++ {
		ctr[j] = 0.0
		for i := 0; i < n; i++ {
			ctr[j] += pts[i][j]
		}
		ctr[j] /= float64(n)
	}
	fmt.Printf("{")
	for i := 0; i < n; i++ {
		fmt.Printf("{")
		for j := 0; j < d; j++ {
			fmt.Printf("%g", pts[i][j])
			if j < d-1 {
				fmt.Printf(", ")
			}
		}
		fmt.Printf("}")
		if i < n-1 {
			fmt.Printf(", ")
		}
	}
	fmt.Printf("} => Centroid: {")
	for j := 0; j < d; j++ {
		fmt.Printf("%g", ctr[j])
		if j < d-1 {
			fmt.Printf(", ")
		}
	}
	fmt.Printf("}\n")
}

func main() {
	pts1 := [][]float64{{1}, {2}, {3}}
	pts2 := [][]float64{{8, 2}, {0, 0}}
	pts3 := [][]float64{{5, 5, 0}, {10, 10, 0}}
	pts4 := [][]float64{{1, 3.1, 6.5}, {-2, -5, 3.4}, {-7, -4, 9}, {2, 0, 3}}
	pts5 := [][]float64{{0, 0, 0, 0, 1}, {0, 0, 0, 1, 0}, {0, 0, 1, 0, 0}, {0, 1, 0, 0, 0}}
	centroid(pts1)
	centroid(pts2)
	centroid(pts3)
	centroid(pts4)
	centroid(pts5)
}
