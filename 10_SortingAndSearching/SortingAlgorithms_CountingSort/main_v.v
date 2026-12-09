// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Adapted from the Rosetta Code V solution (GFDL 1.3), updated for a bug in the original (the range loop skipped the max value). See ATTRIBUTION.md.
fn counting_sort(mut arr []int, min int, max int) {
	mut count := [0].repeat(max - min + 1)
	for i in 0 .. arr.len {
		nbr := arr[i]
		ndx1 := nbr - min
		count[ndx1] = count[ndx1] + 1
	}
	mut z := 0
	for i in min .. max + 1 {
		curr := i - min
		for count[curr] > 0 {
			arr[z] = i
			z++
			count[curr]--
		}
	}
}

fn sort_array(mut a []int) {
	mut lo := a[0]
	mut hi := a[0]
	for v in a {
		if v < lo {
			lo = v
		}
		if v > hi {
			hi = v
		}
	}
	counting_sort(mut a, lo, hi)
}

fn main() {
	mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
	println(a.map(it.str()).join(' '))
	sort_array(mut a)
	println(a.map(it.str()).join(' '))
}
