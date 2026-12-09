package main

import (
	"fmt"
	"math"
	"math/rand"
)

func fib() func() int {
	a, b := 1, 1
	return func() int {
		defer func() { a, b = b, a+b }()
		return a
	}
}

func powerOfThrees() func() int {
	k := 0
	return func() int {
		defer func() { k++ }()
		return int(math.Pow(3, float64(k)))
	}
}

func heads(s func() int) func() int {
	return func() int {
		a := s()
		return int(a / int(math.Pow10(int(math.Log10(float64(a))))))
	}
}

func showDist(title string, s func() int) {
	c := make(map[int]int)
	size := 0
	for i := 0; i < 1000; i++ {
		a := s()
		c[a]++
		size++
	}

	expected := make([]float64, 9)
	for i := 0; i < 9; i++ {
		expected[i] = math.Log10(1 + 1/float64(i+1))
	}

	fmt.Printf("\n%s Benfords deviation\n", title)
	for d := 1; d <= 9; d++ {
		r := float64(c[d]) / float64(size)
		e := expected[d-1]
		fmt.Printf("%5.1f%% %5.1f%%  %5.1f%%\n", r*100., e*100., math.Abs(r-e)*100.)
	}
}

func rand1000() func() int {
	return func() int {
		return rand.Intn(9999) + 1
	}
}

func main() {
	showDist("fibbed", heads(fib()))
	showDist("threes", heads(powerOfThrees()))
	showDist("random", heads(rand1000()))
}
