// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Transliterated from main_c.c (the Rosetta Code V section holds Joy-style code for a different language, not usable V). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn quicksort(mut a []int, lo int, len int) {
	if len < 2 {
		return
	}
	pivot := a[lo + len / 2]
	mut i := 0
	mut j := len - 1
	for {
		for a[lo + i] < pivot {
			i++
		}
		for a[lo + j] > pivot {
			j--
		}
		if i >= j {
			break
		}
		temp := a[lo + i]
		a[lo + i] = a[lo + j]
		a[lo + j] = temp
		i++
		j--
	}
	quicksort(mut a, lo, i)
	quicksort(mut a, lo + i, len - i)
}

fn join(arr []int) string {
	return arr.map(it.str()).join(' ')
}

fn main() {
	mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
	println(join(a))
	quicksort(mut a, 0, a.len)
	println(join(a))
}
