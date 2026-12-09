// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn comb_sort(mut a []int) {
	if a.len < 2 {
		return
	}
	for gap := a.len; ; {
		if gap > 1 {
			gap = gap * 4 / 5
		}
		mut swapped := false
		for i := 0; ; {
			if a[i] > a[i + gap] {
				a[i], a[i + gap] = a[i + gap], a[i]
				swapped = true
			}
			i++
			if i + gap >= a.len {
				break
			}
		}
		if gap == 1 && !swapped {
			break
		}
	}
}

fn sort_array(mut a []int) {
	comb_sort(mut a)
}

fn main() {
	mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
	println(a.map(it.str()).join(' '))
	sort_array(mut a)
	println(a.map(it.str()).join(' '))
}
