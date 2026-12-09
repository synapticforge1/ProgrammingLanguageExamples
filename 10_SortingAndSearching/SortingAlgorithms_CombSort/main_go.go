// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

func combSort(a []int) {
	if len(a) < 2 {
		return
	}
	for gap := len(a); ; {
		if gap > 1 {
			gap = gap * 4 / 5
		}
		swapped := false
		for i := 0; ; {
			if a[i] > a[i+gap] {
				a[i], a[i+gap] = a[i+gap], a[i]
				swapped = true
			}
			i++
			if i+gap >= len(a) {
				break
			}
		}
		if gap == 1 && !swapped {
			break
		}
	}
}

func sortArray(a []int) {
	combSort(a)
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
