// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
package main

import (
	"fmt"
	"math"
)

type cheb struct {
	c        []float64
	min, max float64
}

func main() {
	fn := math.Cos
	c := newCheb(0, 1, 10, 10, fn)
	fmt.Println("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12")
	const n = 20
	for i := 0.; i <= n; i++ {
		x := (c.min*(n-i) + c.max*i) / n
		computed := fn(x)
		approx := c.eval(x)
		check := "no"
		if math.Abs(approx-computed) < 1e-12 {
			check = "yes"
		}
		fmt.Printf("\t%.3f \t%.10f \t%.10f \t%s\n", x, computed, approx, check)
	}
}

func newCheb(min, max float64, nCoeff, nNodes int, fn func(float64) float64) *cheb {
	c := &cheb{
		c:   make([]float64, nCoeff),
		min: min,
		max: max,
	}
	f := make([]float64, nNodes)
	p := make([]float64, nNodes)
	z := .5 * (max + min)
	r := .5 * (max - min)
	for k := 0; k < nNodes; k++ {
		p[k] = math.Pi * (float64(k) + .5) / float64(nNodes)
		f[k] = fn(z + math.Cos(p[k])*r)
	}
	n2 := 2 / float64(nNodes)
	for j := 0; j < nCoeff; j++ {
		sum := 0.
		for k := 0; k < nNodes; k++ {
			sum += f[k] * math.Cos(float64(j)*p[k])
		}
		c.c[j] = sum * n2
	}
	return c
}

func (c *cheb) eval(x float64) float64 {
	x1 := (2*x - c.min - c.max) / (c.max - c.min)
	x2 := 2 * x1
	var s, t float64
	for j := len(c.c) - 1; j >= 1; j-- {
		t, s = x2*t-s+c.c[j], t
	}
	return x1*t - s + .5*c.c[0]
}
