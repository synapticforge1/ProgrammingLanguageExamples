// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
package main

import "core:fmt"

fibonacci_search :: proc(lys: []i64, val: i64) -> int {
	fib_m_minus_2 := 0
	fib_m_minus_1 := 1
	fib_m := fib_m_minus_1 + fib_m_minus_2
	for fib_m < len(lys) {
		fib_m_minus_2 = fib_m_minus_1
		fib_m_minus_1 = fib_m
		fib_m = fib_m_minus_1 + fib_m_minus_2
	}
	index := -1
	for fib_m > 1 {
		i := min(index + fib_m_minus_2, len(lys) - 1)
		if lys[i] < val {
			fib_m = fib_m_minus_1
			fib_m_minus_1 = fib_m_minus_2
			fib_m_minus_2 = fib_m - fib_m_minus_1
			index = i
		} else if lys[i] > val {
			fib_m = fib_m_minus_2
			fib_m_minus_1 = fib_m_minus_1 - fib_m_minus_2
			fib_m_minus_2 = fib_m - fib_m_minus_1
		} else {
			return i
		}
	}
	if fib_m_minus_1 != 0 && index < len(lys) - 1 && lys[index + 1] == val {
		return index + 1
	}
	return -1
}

show :: proc(lys: []i64, val: i64) {
	index := fibonacci_search(lys, val)
	if index >= 0 {
		fmt.printf("%d: index %d\n", val, index)
	} else {
		fmt.printf("%d: not in the list\n", val)
	}
}

main :: proc() {
	numbers := []i64{1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11}
	fmt.println(numbers)
	for val in ([]i64{6, 1, 11, 0, 12}) {
		show(numbers, val)
	}

	primes := []i64{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31}
	fmt.println(primes)
	for val in ([]i64{2, 3, 13, 29, 31, 1, 12, 40}) {
		show(primes, val)
	}
}
