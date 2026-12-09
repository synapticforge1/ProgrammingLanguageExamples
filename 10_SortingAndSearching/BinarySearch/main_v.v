// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn binary_search_rec(a []f64, value f64, low int, high int) int { // recursive
	if high <= low {
		return -1
	}
	mid := (low + high) / 2
	if a[mid] > value {
		return binary_search_rec(a, value, low, mid - 1)
	} else if a[mid] < value {
		return binary_search_rec(a, value, mid + 1, high)
	}
	return mid
}

fn binary_search_it(a []f64, value f64) int { // iterative
	mut low := 0
	mut high := a.len - 1
	for low <= high {
		mid := (low + high) / 2
		if a[mid] > value {
			high = mid - 1
		} else if a[mid] < value {
			low = mid + 1
		} else {
			return mid
		}
	}
	return -1
}

fn report(x int, i int) {
	if i >= 0 {
		println('${x} is at index ${i}.')
	} else {
		println('${x} is not found.')
	}
}

fn main() {
	f_list := [f64(-31), 0, 1, 2, 2, 4, 65, 83, 99, 782]
	report(2, binary_search_it(f_list, 2))
	report(782, binary_search_it(f_list, 782))
	report(5, binary_search_rec(f_list, 5, 0, f_list.len))
	report(-31, binary_search_rec(f_list, -31, 0, f_list.len))
}
