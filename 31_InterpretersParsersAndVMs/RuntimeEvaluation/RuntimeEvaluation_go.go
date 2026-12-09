package main

import (
	"fmt"
	"math"
)

func main() {
	a, b := -5, 7
	ans := math.Abs(float64(a * b))
	fmt.Println(ans)
}
