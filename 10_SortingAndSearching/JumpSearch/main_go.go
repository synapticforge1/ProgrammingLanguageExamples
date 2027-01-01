// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
package main

import (
	"fmt"
	"math"
	"strings"
)

func jumpSearch(a []int64, val int64) int64 {
	length := int64(len(a))
	jump := int64(math.Sqrt(float64(length)))
	left, right := int64(0), int64(0)
	for left < length && a[left] <= val {
		right = min(length-1, left+jump)
		if a[left] <= val && a[right] >= val {
			break
		}
		left += jump
	}
	if left >= length || a[left] > val {
		return -1
	}
	right = min(length-1, right)
	for i := left; i <= right && a[i] <= val; i++ {
		if a[i] == val {
			return i
		}
	}
	return -1
}

func show(a []int64, val int64) {
	if index := jumpSearch(a, val); index >= 0 {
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
	numbers := []int64{1, 2, 3, 4, 5, 6, 7, 8, 9}
	printList(numbers)
	for _, val := range []int64{5, 1, 9, 0, 10} {
		show(numbers, val)
	}

	primes := []int64{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31}
	printList(primes)
	for _, val := range []int64{2, 3, 13, 29, 31, 1, 12, 40} {
		show(primes, val)
	}
}
