// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
import math

fn binary_search(lys []i64, val i64) int {
	mut first := 0
	mut last := lys.len - 1
	mut index := -1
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

fn exponential_search(lys []i64, val i64) int {
	if lys[0] == val {
		return 0
	}
	mut index := 1
	for index < lys.len && lys[index] <= val {
		index *= 2
	}
	return binary_search(lys[..math.min(index, lys.len)], val)
}

fn show(lys []i64, val i64) {
	index := exponential_search(lys, val)
	if index >= 0 {
		println('${val}: index ${index}')
	} else {
		println('${val}: not in the list')
	}
}

fn main() {
	numbers := [i64(1), 2, 3, 4, 5, 6, 7, 8]
	println(numbers)
	for val in [i64(3), 1, 8, 0, 9] {
		show(numbers, val)
	}

	primes := [i64(2), 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
	println(primes)
	for val in [i64(2), 3, 13, 29, 31, 1, 12, 40] {
		show(primes, val)
	}
}
