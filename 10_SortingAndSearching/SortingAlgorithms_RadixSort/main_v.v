// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Written for this collection from the task description (Rosetta Code has no V (Vlang) solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// LSD radix sort (base 10); values are offset by the minimum so negatives work.
fn radix_sort(mut a []int) {
	mut mn := a[0]
	mut mx := a[0]
	for x in a {
		if x < mn {
			mn = x
		}
		if x > mx {
			mx = x
		}
	}
	mut b := []int{len: a.len}
	mut e := 1
	for (mx - mn) / e > 0 {
		mut cnt := []int{len: 10}
		for x in a {
			cnt[((x - mn) / e) % 10]++
		}
		for d in 1 .. 10 {
			cnt[d] += cnt[d - 1]
		}
		for i := a.len - 1; i >= 0; i-- {
			d := ((a[i] - mn) / e) % 10
			cnt[d]--
			b[cnt[d]] = a[i]
		}
		for i in 0 .. a.len {
			a[i] = b[i]
		}
		e *= 10
	}
}

fn join(arr []int) string {
	return arr.map(it.str()).join(' ')
}

fn main() {
	mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
	println(join(a))
	radix_sort(mut a)
	println(join(a))
}
