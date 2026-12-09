// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn circle_sort(mut a []int, l int, h int, s int) int {
	mut hi := h
	mut lo := l
	mut swaps := s
	if lo == hi {
		return swaps
	}
	high, low := hi, lo
	mid := (hi - lo) / 2
	for lo < hi {
		if a[lo] > a[hi] {
			a[lo], a[hi] = a[hi], a[lo]
			swaps++
		}
		lo++
		hi--
	}
	if lo == hi {
		if a[lo] > a[hi + 1] {
			a[lo], a[hi + 1] = a[hi + 1], a[lo]
			swaps++
		}
	}
	swaps = circle_sort(mut a, low, low + mid, swaps)
	swaps = circle_sort(mut a, low + mid + 1, high, swaps)
	return swaps
}

fn sort_array(mut a []int) {
	for circle_sort(mut a, 0, a.len - 1, 0) != 0 {
		// empty block
	}
}

fn main() {
	mut a := [5, -1, 101, -4, 0, 1, 8, 6, 2, 3]
	println(a.map(it.str()).join(' '))
	sort_array(mut a)
	println(a.map(it.str()).join(' '))
}
