// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
package main

import "core:fmt"

binary_search :: proc(lys: []i64, val: i64) -> int {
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

exponential_search :: proc(lys: []i64, val: i64) -> int {
	if lys[0] == val {
		return 0
	}
	index := 1
	for index < len(lys) && lys[index] <= val {
		index *= 2
	}
	return binary_search(lys[:min(index, len(lys))], val)
}

show :: proc(lys: []i64, val: i64) {
	index := exponential_search(lys, val)
	if index >= 0 {
		fmt.printf("%d: index %d\n", val, index)
	} else {
		fmt.printf("%d: not in the list\n", val)
	}
}

main :: proc() {
	numbers := []i64{1, 2, 3, 4, 5, 6, 7, 8}
	fmt.println(numbers)
	for val in ([]i64{3, 1, 8, 0, 9}) {
		show(numbers, val)
	}

	primes := []i64{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31}
	fmt.println(primes)
	for val in ([]i64{2, 3, 13, 29, 31, 1, 12, 40}) {
		show(primes, val)
	}
}
