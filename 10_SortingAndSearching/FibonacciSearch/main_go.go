// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
package main

import (
	"fmt"
	"strings"
)

func fibonacciSearch(lys []int64, val int64) int {
	fibMMinus2 := 0
	fibMMinus1 := 1
	fibM := fibMMinus1 + fibMMinus2
	for fibM < len(lys) {
		fibMMinus2 = fibMMinus1
		fibMMinus1 = fibM
		fibM = fibMMinus1 + fibMMinus2
	}
	index := -1
	for fibM > 1 {
		i := min(index+fibMMinus2, len(lys)-1)
		if lys[i] < val {
			fibM = fibMMinus1
			fibMMinus1 = fibMMinus2
			fibMMinus2 = fibM - fibMMinus1
			index = i
		} else if lys[i] > val {
			fibM = fibMMinus2
			fibMMinus1 = fibMMinus1 - fibMMinus2
			fibMMinus2 = fibM - fibMMinus1
		} else {
			return i
		}
	}
	if fibMMinus1 != 0 && index < len(lys)-1 && lys[index+1] == val {
		return index + 1
	}
	return -1
}

func show(lys []int64, val int64) {
	index := fibonacciSearch(lys, val)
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
	numbers := []int64{1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11}
	printList(numbers)
	for _, val := range []int64{6, 1, 11, 0, 12} {
		show(numbers, val)
	}

	primes := []int64{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31}
	printList(primes)
	for _, val := range []int64{2, 3, 13, 29, 31, 1, 12, 40} {
		show(primes, val)
	}
}
