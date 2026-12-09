package main

import (
	"fmt"
	"math"
)

func testFunc(x float64) float64 {
	return math.Cos(x)
}

func mapper(x, min_x, max_x, min_to, max_to float64) float64 {
	return (x-min_x)/(max_x-min_x)*(max_to-min_to) + min_to
}

func chebCoef(funcToApprox func(float64) float64, n int, min, max float64) []float64 {
	coef := make([]float64, n)
	for i := 0; i < n; i++ {
		f := funcToApprox(mapper(math.Cos(math.Pi*(float64(i)+0.5)/float64(n)), -1, 1, min, max)) * 2 / float64(n)
		for j := 0; j < n; j++ {
			coef[j] += f * math.Cos(math.Pi*float64(j)*(float64(i)+0.5)/float64(n))
		}
	}
	return coef
}

func chebApprox(x float64, n int, min, max float64, coef []float64) float64 {
	a := 1.0
	b := mapper(x, min, max, -1, 1)
	c := math.NaN()
	res := coef[0]/2 + coef[1]*b
	x2 := 2 * b
	i := 2
	for i < n {
		c = x2*b - a
		res += coef[i] * c
		a, b = b, c
		i++
	}
	return res
}

func main() {
	N := 10
	min := 0.0
	max := 1.0
	c := chebCoef(testFunc, N, min, max)
	fmt.Println("Coefficients:")
	for i := range c {
		fmt.Printf("\t %s", c[i])
	}
	fmt.Printf("\n\nApproximation:\n\t x \t func(x) \t approx \t diff")
	for i := 0; i < 20; i++ {
		x := mapper(float64(i), 0.0, 20.0, min, max)
		f := testFunc(x)
		approx := chebApprox(x, N, min, max, c)
		fmt.Printf("\t%1.3f \t%10.10f \t%10.10f \t% 4.2e\n", x, f, approx, approx-f)
	}
}
