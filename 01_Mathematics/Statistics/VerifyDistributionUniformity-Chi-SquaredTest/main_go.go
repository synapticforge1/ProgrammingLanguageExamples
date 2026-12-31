// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The solution divides the number of steps by gamma(a) instead of the integral, which is right only when gamma(a) = 1, as here (4 degrees of freedom); this version divides the integral.
package main

import (
	"fmt"
	"math"
	"strings"
)

type ifctn func(float64) float64

func simpson38(f ifctn, a, b float64, n int) float64 {
	h := (b - a) / float64(n)
	h1 := h / 3
	sum := f(a) + f(b)
	for j := 3*n - 1; j > 0; j-- {
		if j%3 == 0 {
			sum += 2 * f(a+h1*float64(j))
		} else {
			sum += 3 * f(a+h1*float64(j))
		}
	}
	return h * sum / 8
}

func gammaIncQ(a, x float64) float64 {
	aa1 := a - 1
	var f ifctn = func(t float64) float64 {
		return math.Pow(t, aa1) * math.Exp(-t)
	}
	y := aa1
	h := 1.5e-2
	for f(y)*(x-y) > 2e-8 && y < x {
		y += .4
	}
	if y > x {
		y = x
	}
	return 1 - simpson38(f, 0, y, int(y/h))/math.Gamma(a)
}

func chi2ud(ds []int) float64 {
	var sum, expected float64
	for _, d := range ds {
		expected += float64(d)
	}
	expected /= float64(len(ds))
	for _, d := range ds {
		x := float64(d) - expected
		sum += x * x
	}
	return sum / expected
}

func chi2p(dof int, distance float64) float64 {
	return gammaIncQ(.5*float64(dof), .5*distance)
}

const sigLevel = .05

func main() {
	for _, dset := range [][]int{
		{199809, 200665, 199607, 200270, 199649},
		{522573, 244456, 139979, 71531, 21461},
	} {
		utest(dset)
	}
}

func utest(dset []int) {
	fmt.Printf("Data set: %s\n", strings.ReplaceAll(fmt.Sprint(dset), " ", ", "))

	dof := len(dset) - 1
	dist := chi2ud(dset)
	fmt.Printf("dof: %d distance: %.4f\n", dof, dist)

	p := chi2p(dof, dist)
	fmt.Printf("probability: %.4f\n", p)

	uniform := "No"
	if p > sigLevel {
		uniform = "Yes"
	}
	fmt.Println("uniform? ", uniform)
}
