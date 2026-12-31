// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data; the naive method is added. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
package main

import (
	"fmt"
	"math"
	"strings"
)

func main() {
	sample(10)
	sample(100)
	sample(1000)
	sample(10000)
	sample(100000)
}

var state int64 = 1

func nextFloat64() float64 {
	state = state * 48271 % 2147483647
	return float64(state) / 2147483647
}

func sample(n int) {
	// generate data
	d := make([]float64, n)
	for i := range d {
		d[i] = nextFloat64()
	}
	fmt.Printf("\n##\n## %d numbers\n##\n", n)
	// show mean, standard deviation
	var sum, ssq float64
	for _, s := range d {
		sum += s
		ssq += s * s
	}
	m := sum / float64(n)
	var sdq float64
	for _, s := range d {
		sdq += (s - m) * (s - m)
	}
	fmt.Printf("  Naive  method: sd: %8.6f, mean: %8.6f\n", math.Sqrt(sdq/float64(n)), m)
	fmt.Printf("  Second method: sd: %8.6f, mean: %8.6f\n", math.Sqrt(ssq/float64(n)-m*m), m)
	fmt.Println()
	// show histogram
	h := make([]int, 10)
	most := 0
	for _, s := range d {
		h[int(s*10)]++
		most = max(most, h[int(s*10)])
	}
	for i, c := range h {
		fmt.Printf("%3.1f: %s\n", float64(i)/10, strings.Repeat("+", c*50/most))
	}
	fmt.Println()
}
