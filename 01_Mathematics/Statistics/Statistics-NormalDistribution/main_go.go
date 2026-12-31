// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (cosine before sine, and the histogram after the smallest and largest value are known). See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: NormFloat64 in math/rand and math/rand/v2.
package main

import (
	"fmt"
	"math"
)

var state uint64 = 1

// the next uniform value, never 0
func uniform() float64 {
	state = state * 48271 % 2147483647
	return float64(state) / 2147483647
}

// Box-Muller
func norm2() (c, s float64) {
	r := math.Sqrt(-2 * math.Log(uniform()))
	s, c = math.Sincos(2 * math.Pi * uniform())
	return c * r, s * r
}

func main() {
	const (
		n      = 100000
		bins   = 50
		mean   = 50
		stddev = 4
	)
	var sum, sumSq float64
	lo, hi := math.Inf(1), math.Inf(-1)
	data := make([]float64, 0, n)
	for i, accum := 0, func(v float64) {
		sum += v
		sumSq += v * v
		lo = math.Min(lo, v)
		hi = math.Max(hi, v)
		data = append(data, v)
	}; i < n/2; i++ {
		v1, v2 := norm2()
		accum(mean + stddev*v1)
		accum(mean + stddev*v2)
	}
	m := sum / n
	fmt.Printf("Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values\n",
		m, math.Sqrt(sumSq/float64(n)-m*m), hi, lo, n)

	h := make([]int, bins)
	width := (hi - lo) / bins
	for _, v := range data {
		b := int((v - lo) / width)
		if b >= bins { // the largest value lies on the last edge
			b = bins - 1
		}
		h[b]++
	}
	fmt.Println("Histogram data:")
	for i, p := range h {
		start := lo + float64(i)*width
		fmt.Printf("Bin %d: [%.2f, %.2f] Count: %d\n", i+1, start, start+width, p)
	}
}
