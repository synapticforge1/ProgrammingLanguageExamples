// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

func main() {
	list := []int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	fmt.Println(strings.Trim(fmt.Sprint(list), "[]"))

	bubblesort(list)
	fmt.Println(strings.Trim(fmt.Sprint(list), "[]"))
}

func bubblesort(a []int) {
	for itemCount := len(a) - 1; ; itemCount-- {
		hasChanged := false
		for index := 0; index < itemCount; index++ {
			if a[index] > a[index+1] {
				a[index], a[index+1] = a[index+1], a[index]
				hasChanged = true
			}
		}
		if !hasChanged {
			break
		}
	}
}
