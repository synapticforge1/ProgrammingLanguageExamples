// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Adapted from the Rosetta Code Go solution (GFDL 1.3): the RC plotting code is dropped (needs gonum/plot) and the shell and radix sorts, which the RC Go code lacks, are added from the Rosetta Code Java solution. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"os"
	"time"
)

// Step 1, sort routines.
// These functions are copied without changes from the RC tasks Bubble Sort,
// Insertion sort, and Quicksort.

func bubblesort(a []int) {
	for itemCount := len(a) - 1; ; itemCount-- {
		hasChanged := false
		for index := 0; index < itemCount; index++ {
			if a[index] > a[index+1] {
				a[index], a[index+1] = a[index+1], a[index]
				hasChanged = true
			}
		}
		if hasChanged == false {
			break
		}
	}
}

func insertionsort(a []int) {
	for i := 1; i < len(a); i++ {
		value := a[i]
		j := i - 1
		for j >= 0 && a[j] > value {
			a[j+1] = a[j]
			j = j - 1
		}
		a[j+1] = value
	}
}

func quicksort(a []int) {
	var pex func(int, int)
	pex = func(lower, upper int) {
		for {
			switch upper - lower {
			case -1, 0:
				return
			case 1:
				if a[upper] < a[lower] {
					a[upper], a[lower] = a[lower], a[upper]
				}
				return
			}
			bx := (upper + lower) / 2
			b := a[bx]
			lp := lower
			up := upper
		outer:
			for {
				for lp < upper && !(b < a[lp]) {
					lp++
				}
				for {
					if lp > up {
						break outer
					}
					if a[up] < b {
						break
					}
					up--
				}
				a[lp], a[up] = a[up], a[lp]
				lp++
				up--
			}
			if bx < lp {
				if bx < lp-1 {
					a[bx], a[lp-1] = a[lp-1], b
				}
				up = lp - 2
			} else {
				if bx > lp {
					a[bx], a[lp] = a[lp], b
				}
				up = lp - 1
				lp++
			}
			if up-lower < upper-lp {
				pex(lower, up)
				lower = lp
			} else {
				pex(lp, upper)
				upper = up
			}
		}
	}
	pex(0, len(a)-1)
}

// radix and shell sorts from the Rosetta Code Java solution
func radixsort(a []int) {
	max := 0
	for _, v := range a {
		if v > max {
			max = v
		}
	}
	n := len(a)
	for exponent := 1; max/exponent > 0; exponent *= 10 {
		output := make([]int, n)
		var count [10]int
		for i := 0; i < n; i++ {
			count[(a[i]/exponent)%10]++
		}
		for i := 1; i <= 9; i++ {
			count[i] += count[i-1]
		}
		for i := n - 1; i >= 0; i-- {
			t := (a[i] / exponent) % 10
			output[count[t]-1] = a[i]
			count[t]--
		}
		copy(a, output)
	}
}

func shellsort(a []int) {
	for _, gap := range []int{701, 301, 132, 57, 23, 10, 4, 1} { // Marcin Ciura's gap sequence
		for i := gap; i < len(a); i++ {
			temp := a[i]
			j := i
			for j >= gap && a[j-gap] > temp {
				a[j] = a[j-gap]
				j -= gap
			}
			a[j] = temp
		}
	}
}

// Step 2.0 sequence routines.

func ones(n int) []int {
	s := make([]int, n)
	for i := range s {
		s[i] = 1
	}
	return s
}

func ascending(n int) []int {
	s := make([]int, n)
	for i := range s {
		s[i] = i + 1
	}
	return s
}

// Fixed-seed LCG instead of rand.Perm so every language produces the same sequence
func shuffled(n int) []int {
	s := make([]int, n)
	var state uint32 = 12345
	for i := range s {
		state = (state*1103515245 + 12345) & 0x7fffffff
		s[i] = 1 + int((state>>8)%uint32(10*n))
	}
	return s
}

var (
	sortName = []string{"Bubble", "Insert", "Quick", "Radix", "Shell"}
	sortFunc = []func([]int){bubblesort, insertionsort, quicksort, radixsort, shellsort}
	dataName = []string{"All Ones", "Ascending", "Random"}
	dataFunc = []func(int) []int{ones, ascending, shuffled}
)

func main() {
	for _, n := range []int{1, 10, 100, 300} {
		for dx := range dataFunc {
			for sx := range sortFunc {
				s := dataFunc[dx](n)
				start := time.Now()
				sortFunc[sx](s)
				micros := time.Since(start).Microseconds()
				ok := true
				sum := 0
				for i, v := range s {
					if i > 0 && s[i-1] > v {
						ok = false
					}
					sum += v
				}
				fmt.Printf("%s %s n=%d sorted=%t sum=%d\n", dataName[dx], sortName[sx], n, ok, sum)
				fmt.Fprintf(os.Stderr, "time %s %s n=%d: %d us\n", dataName[dx], sortName[sx], n, micros)
			}
		}
	}
}
