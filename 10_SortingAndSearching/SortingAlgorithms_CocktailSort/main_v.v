// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn sort_array(mut arr []int) {
	for {
		mut swapped := false
		for i := 0; i < arr.len - 1; i++ {
			if arr[i] > arr[i + 1] {
				temp := arr[i]
				arr[i] = arr[i + 1]
				arr[i + 1] = temp
				swapped = true
			}
		}
		if !swapped {
			break
		}
		swapped = false
		for i := arr.len - 2; i >= 0; i-- {
			if arr[i] > arr[i + 1] {
				temp := arr[i]
				arr[i] = arr[i + 1]
				arr[i + 1] = temp
				swapped = true
			}
		}
		if !swapped {
			break
		}
	}
}

fn main() {
	mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
	println(a.map(it.str()).join(' '))
	sort_array(mut a)
	println(a.map(it.str()).join(' '))
}
