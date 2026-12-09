package main

import (
	"fmt"
)

func Invsqr(n float64) float64 {
	return 1 / (n * n)
}

func main() {
	start, end := 1, 1000
	var sum float64 = 0.0
	for i := start; i <= end; i++ {
		sum += Invsqr(float64(i))
	}
	fmt.Printf("%16.14f\n", sum)
}
