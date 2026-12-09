package main

import (
	"fmt"
)

func primeFactors(n uint64, factors *[]uint64) {
	if n < 2 {
		return
	}
	inc := []uint64{4, 2, 4, 2, 4, 6, 2, 6}
	for n%2 == 0 {
		*factors = append(*factors, 2)
		n /= 2
	}
	for n%3 == 0 {
		*factors = append(*factors, 3)
		n /= 3
	}
	for n%5 == 0 {
		*factors = append(*factors, 5)
		n /= 5
	}
	for k, i := uint64(7), 0; k*k <= n; {
		if n%k == 0 {
			*factors = append(*factors, k)
			n /= k
		} else {
			k += inc[i]
			i = (i + 1) % 8
		}
	}
	if n > 1 {
		*factors = append(*factors, n)
	}
}

func D(n float64) float64 {
	if n < 0 {
		return -D(-n)
	}
	if n < 2 {
		return 0
	}
	var length int
	var f []uint64
	if n < 1e19 {
		primeFactors(uint64(n), &f)
		length = len(f)
	} else {
		g := uint64(n / 100)
		primeFactors(g, &f)
		length = len(f)
		f = append(f, 2, 2, 5, 5)
		length += 4
	}
	if length == 1 {
		return 1
	}
	if length == 2 {
		return float64(f[0] + f[1])
	}
	d := n / float64(f[0])
	return D(d)*float64(f[0]) + d
}

func main() {
	ad := make([]uint64, 200)
	var pow float64
	for n := -99; n < 101; n++ {
		ad[n+99] = uint64(D(float64(n)))
	}
	for n := 0; n < 200; n++ {
		fmt.Printf("%4d ", ad[n])
		if (n+1)%10 == 0 {
			fmt.Println()
		}
	}
	fmt.Println()
	pow = 1
	for m := 1; m < 21; m++ {
		pow *= 10
		fmt.Printf("D(10^%-2d) / 7 = %.0f\n", m, D(pow)/7)
	}
}
