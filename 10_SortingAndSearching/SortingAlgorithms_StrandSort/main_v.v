// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Written for this collection from the task description (Rosetta Code has no V (Vlang) solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// merge two sorted arrays
fn strand_sort_range(x []int, y []int) []int {
	mut out := []int{cap: x.len + y.len}
	mut i := 0
	mut j := 0
	for i < x.len && j < y.len {
		if x[i] <= y[j] {
			out << x[i]
			i++
		} else {
			out << y[j]
			j++
		}
	}
	for i < x.len {
		out << x[i]
		i++
	}
	for j < y.len {
		out << y[j]
		j++
	}
	return out
}

// repeatedly pull an ascending strand out of the input and merge it into the result
fn strand_sort(mut a []int) {
	mut rem := a.clone()
	mut res := []int{}
	for rem.len > 0 {
		mut sub := [rem[0]]
		mut keep := []int{}
		for i in 1 .. rem.len {
			if rem[i] >= sub[sub.len - 1] {
				sub << rem[i]
			} else {
				keep << rem[i]
			}
		}
		rem = keep.clone()
		res = strand_sort_range(res, sub)
	}
	for i in 0 .. a.len {
		a[i] = res[i]
	}
}

fn join(arr []int) string {
	return arr.map(it.str()).join(' ')
}

fn main() {
	mut a := [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
	println(join(a))
	strand_sort(mut a)
	println(join(a))
}
