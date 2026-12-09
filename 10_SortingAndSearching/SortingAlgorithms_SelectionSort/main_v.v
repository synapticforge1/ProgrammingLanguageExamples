// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Transliterated from main_c.c (Rosetta Code has no V (Vlang) solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn selection_sort(mut a []int) {
	for i in 0 .. a.len - 1 {
		mut m := i
		for j in i + 1 .. a.len {
			if a[j] < a[m] {
				m = j
			}
		}
		a[i], a[m] = a[m], a[i]
	}
}

fn join(arr []int) string {
	return arr.map(it.str()).join(' ')
}

fn main() {
	mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
	println(join(a))
	selection_sort(mut a)
	println(join(a))
}
