// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for the shared test data (uint64 trial division instead of big.Int). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
)

var numbers = []uint64{
	112272537195293,
	112582718962171,
	112272537095293,
	115280098190773,
	115797840077099,
	1099726829285419,
}

// result associates a number's index with its lowest prime factor, so it can travel over a channel.
type result struct {
	index  int
	lowest uint64
}

func lowestFactor(n, start uint64) uint64 {
	if n%2 == 0 {
		return 2
	}
	searchMax := uint64(math.Sqrt(float64(n))) + 1
	for i := start; i < searchMax; i += 2 {
		if n%i == 0 {
			return i
		}
	}
	return n
}

// decomp is run as a goroutine, one per number, and sends its result on the channel.
func decomp(i int, n uint64, rCh chan result) {
	rCh <- result{i, lowestFactor(n, 3)}
}

func main() {
	rCh := make(chan result)
	for i, n := range numbers {
		go decomp(i, n, rCh)
	}

	// Results arrive in completion order; store them by index so output order is fixed.
	lowest := make([]uint64, len(numbers))
	for range numbers {
		r := <-rCh
		lowest[r.index] = r.lowest
	}

	fmt.Println("For these numbers:")
	for _, n := range numbers {
		fmt.Println(n)
	}

	best := 0
	for i := 1; i < len(numbers); i++ {
		if lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best]) {
			best = i
		}
	}

	n, low := numbers[best], lowest[best]
	pf := []uint64{}
	for n > 1 {
		pf = append(pf, low)
		n /= low
		low = lowestFactor(n, max(low, 3))
	}
	fmt.Printf("The one with the largest minimum prime factor is %d:\n", numbers[best])
	fmt.Print("All its prime factors in order are: [")
	for i, f := range pf {
		if i > 0 {
			fmt.Print(", ")
		}
		fmt.Print(f)
	}
	fmt.Println("]")
}
