// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

import "runtime"

var aMin, aMax = -1000, 1000

func countingSort(a []int, aMin, aMax int) {
	defer func() {
		if x := recover(); x != nil {
			// one error we'll handle and print a little nicer message
			if _, ok := x.(runtime.Error); ok &&
				strings.HasSuffix(x.(error).Error(), "index out of range") {
				fmt.Printf("data value out of range (%d..%d)\n", aMin, aMax)
				return
			}
			// anything else, we re-panic
			panic(x)
		}
	}()

	count := make([]int, aMax-aMin+1)
	for _, x := range a {
		count[x-aMin]++
	}
	z := 0
	// optimization over task pseudocode:   variable c is used instead of
	// count[i-min].  This saves some unneccessary calculations.
	for i, c := range count {
		for ; c > 0; c-- {
			a[z] = i + aMin
			z++
		}
	}
}

func sortArray(a []int) {
	countingSort(a, aMin, aMax)
}

func show(a []int) {
	s := make([]string, len(a))
	for i, v := range a {
		s[i] = fmt.Sprint(v)
	}
	fmt.Println(strings.Join(s, " "))
}

func main() {
	a := []int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	show(a)
	sortArray(a)
	show(a)
}
