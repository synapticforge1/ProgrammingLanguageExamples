// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
package main

import "core:fmt"
import "core:math"

jump_search :: proc(a: []i64, val: i64) -> i64 {
	length := i64(len(a))
	jump := i64(math.sqrt(f64(length)))
	left, right: i64
	for left < length && a[left] <= val {
		right = min(length - 1, left + jump)
		if a[left] <= val && a[right] >= val {
			break
		}
		left += jump
	}
	if left >= length || a[left] > val {
		return -1
	}
	right = min(length - 1, right)
	for i := left; i <= right && a[i] <= val; i += 1 {
		if a[i] == val {
			return i
		}
	}
	return -1
}

show :: proc(a: []i64, val: i64) {
	index := jump_search(a, val)
	if index >= 0 {
		fmt.printfln("%d: index %d", val, index)
	} else {
		fmt.printfln("%d: not in the list", val)
	}
}

main :: proc() {
	numbers := []i64{1, 2, 3, 4, 5, 6, 7, 8, 9}
	fmt.println(numbers)
	for val in ([]i64{5, 1, 9, 0, 10}) {
		show(numbers, val)
	}

	primes := []i64{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31}
	fmt.println(primes)
	for val in ([]i64{2, 3, 13, 29, 31, 1, 12, 40}) {
		show(primes, val)
	}
}
