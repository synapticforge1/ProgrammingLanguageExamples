// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Transliterated from main_c.c (Rosetta Code has no V (Vlang) solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn stooge_sort_range(mut a []int, i int, j int) {
	if a[j] < a[i] {
		a[i], a[j] = a[j], a[i]
	}
	if j - i > 1 {
		t := (j - i + 1) / 3
		stooge_sort_range(mut a, i, j - t)
		stooge_sort_range(mut a, i + t, j)
		stooge_sort_range(mut a, i, j - t)
	}
}

fn stooge_sort(mut a []int) {
	stooge_sort_range(mut a, 0, a.len - 1)
}

fn join(arr []int) string {
	return arr.map(it.str()).join(' ')
}

fn main() {
	mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
	println(join(a))
	stooge_sort(mut a)
	println(join(a))
}
