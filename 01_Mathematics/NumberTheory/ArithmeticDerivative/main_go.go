// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data; the rcu package (PrimeFactors, PrintTable) is not available, so primeFactors and the printing are written here. See ATTRIBUTION.md.
package main

import (
	"fmt"
)

// primeFactors returns the prime factors of n in ascending order, with repeats (as rcu.PrimeFactors does)
func primeFactors(n int) []int {
	var f []int
	if n < 2 {
		return f
	}
	inc := []int{4, 2, 4, 2, 4, 6, 2, 6}
	for n%2 == 0 {
		f = append(f, 2)
		n /= 2
	}
	for n%3 == 0 {
		f = append(f, 3)
		n /= 3
	}
	for n%5 == 0 {
		f = append(f, 5)
		n /= 5
	}
	for k, i := 7, 0; k*k <= n; {
		if n%k == 0 {
			f = append(f, k)
			n /= k
		} else {
			k += inc[i]
			i = (i + 1) % 8
		}
	}
	if n > 1 {
		f = append(f, n)
	}
	return f
}

func D(n float64) float64 {
	if n < 0 {
		return -D(-n)
	}
	if n < 2 {
		return 0
	}
	var f []int
	if n < 1e19 {
		f = primeFactors(int(n))
	} else {
		g := int(n / 100)
		f = primeFactors(g)
		f = append(f, []int{2, 2, 5, 5}...)
	}
	c := len(f)
	if c == 1 {
		return 1
	}
	if c == 2 {
		return float64(f[0] + f[1])
	}
	d := n / float64(f[0])
	return D(d)*float64(f[0]) + d
}

func main() {
	ad := make([]int, 200)
	for n := -99; n < 101; n++ {
		ad[n+99] = int(D(float64(n)))
	}
	for i, v := range ad {
		fmt.Printf("%4d ", v)
		if (i+1)%10 == 0 {
			fmt.Println()
		}
	}
	fmt.Println()
	pow := 1.0
	for m := 1; m < 21; m++ {
		pow *= 10
		fmt.Printf("D(10^%2d) / 7 = %.0f\n", m, D(pow)/7)
	}
}
