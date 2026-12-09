// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

// translation of pseudo-code
func cocktailShakerSort(a []int) {
	var begin = 0
	var end = len(a) - 2
	for begin <= end {
		newBegin := end
		newEnd := begin
		for i := begin; i <= end; i++ {
			if a[i] > a[i+1] {
				a[i+1], a[i] = a[i], a[i+1]
				newEnd = i
			}
		}
		end = newEnd - 1
		for i := end; i >= begin; i-- {
			if a[i] > a[i+1] {
				a[i+1], a[i] = a[i], a[i+1]
				newBegin = i
			}
		}
		begin = newBegin + 1
	}
}

func sortArray(a []int) {
	cocktailShakerSort(a)
}

func show(a []int) {
	s := make([]string, len(a))
	for i, v := range a {
		s[i] = fmt.Sprint(v)
	}
	fmt.Println(strings.Join(s, " "))
}

func main() {
	a := []int{7, 6, 5, 9, 8, 4, 3, 1, 2, 0}
	show(a)
	sortArray(a)
	show(a)
}
