// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import rand

fn shuffle_array(mut arr []int) {
	for i := arr.len - 1; i >= 0; i-- {
		j := rand.intn(i + 1) or { 0 }
		arr[i], arr[j] = arr[j], arr[i]
	}
}

fn is_sorted(arr []int) bool {
	for i := 0; i < arr.len - 1; i++ {
		if arr[i] > arr[i + 1] {
			return false
		}
	}
	return true
}

fn sort_array(mut arr []int) {
	for !is_sorted(arr) {
		shuffle_array(mut arr)
	}
}

fn main() {
	mut array := [4, 2, 5, 1, 3, 2]
	println(array.map(it.str()).join(' '))
	sort_array(mut array)
	println(array.map(it.str()).join(' '))
}
