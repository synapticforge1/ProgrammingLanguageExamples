// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
package main

import (
	"fmt"
	"strings"
)

func binarySearch(lys []int64, val int64) int {
	first := 0
	last := len(lys) - 1
	index := -1
	for first <= last && index == -1 {
		mid := (first + last) / 2
		if lys[mid] == val {
			index = mid
		} else if val < lys[mid] {
			last = mid - 1
		} else {
			first = mid + 1
		}
	}
	return index
}

func exponentialSearch(lys []int64, val int64) int {
	if lys[0] == val {
		return 0
	}
	index := 1
	for index < len(lys) && lys[index] <= val {
		index *= 2
	}
	return binarySearch(lys[:min(index, len(lys))], val)
}

func show(lys []int64, val int64) {
	index := exponentialSearch(lys, val)
	if index >= 0 {
		fmt.Printf("%d: index %d\n", val, index)
	} else {
		fmt.Printf("%d: not in the list\n", val)
	}
}

func printList(lys []int64) {
	fmt.Println(strings.ReplaceAll(fmt.Sprint(lys), " ", ", "))
}

func main() {
	numbers := []int64{1, 2, 3, 4, 5, 6, 7, 8}
	printList(numbers)
	for _, val := range []int64{3, 1, 8, 0, 9} {
		show(numbers, val)
	}

	primes := []int64{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31}
	printList(primes)
	for _, val := range []int64{2, 3, 13, 29, 31, 1, 12, 40} {
		show(primes, val)
	}
}
