// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
import math

fn fibonacci_search(lys []i64, val i64) int {
	mut fib_m_minus_2 := 0
	mut fib_m_minus_1 := 1
	mut fib_m := fib_m_minus_1 + fib_m_minus_2
	for fib_m < lys.len {
		fib_m_minus_2 = fib_m_minus_1
		fib_m_minus_1 = fib_m
		fib_m = fib_m_minus_1 + fib_m_minus_2
	}
	mut index := -1
	for fib_m > 1 {
		i := math.min(index + fib_m_minus_2, lys.len - 1)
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
	if fib_m_minus_1 != 0 && index < lys.len - 1 && lys[index + 1] == val {
		return index + 1
	}
	return -1
}

fn show(lys []i64, val i64) {
	index := fibonacci_search(lys, val)
	if index >= 0 {
		println('${val}: index ${index}')
	} else {
		println('${val}: not in the list')
	}
}

fn main() {
	numbers := [i64(1), 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
	println(numbers)
	for val in [i64(6), 1, 11, 0, 12] {
		show(numbers, val)
	}

	primes := [i64(2), 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
	println(primes)
	for val in [i64(2), 3, 13, 29, 31, 1, 12, 40] {
		show(primes, val)
	}
}
