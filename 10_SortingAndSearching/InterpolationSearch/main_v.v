// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.

fn interpolation_search(a []i64, val i64) int {
	mut low := 0
	mut high := a.len - 1
	for low <= high && val >= a[low] && val <= a[high] {
		if a[low] == a[high] {
			return low // val lies between two equal numbers, so it is that number
		}
		index := low + int(f64(high - low) / f64(a[high] - a[low]) * f64(val - a[low]))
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

fn show(a []i64, val i64) {
	index := interpolation_search(a, val)
	if index >= 0 {
		println('${val}: index ${index}')
	} else {
		println('${val}: not in the list')
	}
}

fn main() {
	numbers := [i64(1), 2, 3, 4, 5, 6, 7, 8]
	println(numbers)
	for val in [i64(6), 1, 8, 0, 9] {
		show(numbers, val)
	}

	primes := [i64(2), 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
	println(primes)
	for val in [i64(2), 3, 13, 29, 31, 1, 12, 40] {
		show(primes, val)
	}

	single := [i64(4)]
	println(single)
	show(single, 4)
}
