// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.
package main

import (
	"fmt"
	"strings"
)

func interpolationSearch(a []int64, val int64) int64 {
	low, high := int64(0), int64(len(a)-1)
	for low <= high && val >= a[low] && val <= a[high] {
		if a[low] == a[high] {
			return low // val lies between two equal numbers, so it is that number
		}
		index := low + int64(float64(high-low)/float64(a[high]-a[low])*float64(val-a[low]))
		if a[index] == val {
			return index
		}
		if a[index] < val {
			low = index + 1
		} else {
			high = index - 1
		}
	}
	return -1
}

func show(a []int64, val int64) {
	if index := interpolationSearch(a, val); index >= 0 {
		fmt.Printf("%d: index %d\n", val, index)
	} else {
		fmt.Printf("%d: not in the list\n", val)
	}
}

func printList(a []int64) {
	parts := make([]string, len(a))
	for i, v := range a {
		parts[i] = fmt.Sprint(v)
	}
	fmt.Println("[" + strings.Join(parts, ", ") + "]")
}

func main() {
	numbers := []int64{1, 2, 3, 4, 5, 6, 7, 8}
	printList(numbers)
	for _, val := range []int64{6, 1, 8, 0, 9} {
		show(numbers, val)
	}

	primes := []int64{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31}
	printList(primes)
	for _, val := range []int64{2, 3, 13, 29, 31, 1, 12, 40} {
		show(primes, val)
	}

	single := []int64{4}
	printList(single)
	show(single, 4)
}
