// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

func circleSort(a []int, lo, hi, swaps int) int {
	if lo == hi {
		return swaps
	}
	high, low := hi, lo
	mid := (hi - lo) / 2
	for lo < hi {
		if a[lo] > a[hi] {
			a[lo], a[hi] = a[hi], a[lo]
			swaps++
		}
		lo++
		hi--
	}
	if lo == hi {
		if a[lo] > a[hi+1] {
			a[lo], a[hi+1] = a[hi+1], a[lo]
			swaps++
		}
	}
	swaps = circleSort(a, low, low+mid, swaps)
	swaps = circleSort(a, low+mid+1, high, swaps)
	return swaps
}

func sortArray(a []int) {
	for circleSort(a, 0, len(a)-1, 0) != 0 {
		// empty block
	}
}

func show(a []int) {
	s := make([]string, len(a))
	for i, v := range a {
		s[i] = fmt.Sprint(v)
	}
	fmt.Println(strings.Join(s, " "))
}

func main() {
	a := []int{5, -1, 101, -4, 0, 1, 8, 6, 2, 3}
	show(a)
	sortArray(a)
	show(a)
}
