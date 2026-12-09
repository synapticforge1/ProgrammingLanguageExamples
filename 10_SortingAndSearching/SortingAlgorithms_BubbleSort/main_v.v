// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn bubble(mut arr []int) {
	mut count := arr.len
	for {
		if count <= 1 {
			break
		}
		mut has_changed := false
		count--
		for i := 0; i < count; i++ {
			if arr[i] > arr[i + 1] {
				temp := arr[i + 1]
				arr[i + 1] = arr[i]
				arr[i] = temp
				has_changed = true
			}
		}
		if !has_changed {
			break
		}
	}
}

fn join(arr []int) string {
	return arr.map(it.str()).join(' ')
}

fn main() {
	mut arr := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
	println(join(arr))
	bubble(mut arr)
	println(join(arr))
}
