// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
import math

fn jump_search(a []i64, val i64) int {
	length := a.len
	jump := int(math.sqrt(f64(length)))
	mut left := 0
	mut right := 0
	for left < length && a[left] <= val {
		right = math.min(length - 1, left + jump)
		if a[left] <= val && a[right] >= val {
			break
		}
		left += jump
	}
	if left >= length || a[left] > val {
		return -1
	}
	right = math.min(length - 1, right)
	for i := left; i <= right && a[i] <= val; i++ {
		if a[i] == val {
			return i
		}
	}
	return -1
}

fn show(a []i64, val i64) {
	index := jump_search(a, val)
	if index >= 0 {
		println('${val}: index ${index}')
	} else {
		println('${val}: not in the list')
	}
}

fn main() {
	numbers := [i64(1), 2, 3, 4, 5, 6, 7, 8, 9]
	println(numbers)
	for val in [i64(5), 1, 9, 0, 10] {
		show(numbers, val)
	}

	primes := [i64(2), 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
	println(primes)
	for val in [i64(2), 3, 13, 29, 31, 1, 12, 40] {
		show(primes, val)
	}
}
