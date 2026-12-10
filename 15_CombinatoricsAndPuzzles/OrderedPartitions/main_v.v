// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Transliterated from main_kt.kt (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn next_perm(mut perm []int) bool {
	size := perm.len
	mut k := -1
	for i := size - 2; i >= 0; i-- {
		if perm[i] < perm[i + 1] {
			k = i
			break
		}
	}
	if k == -1 {
		return false // last permutation
	}
	for l := size - 1; l >= k; l-- {
		if perm[k] < perm[l] {
			perm[k], perm[l] = perm[l], perm[k]
			mut m := k + 1
			mut n := size - 1
			for m < n {
				perm[m], perm[n] = perm[n], perm[m]
				m++
				n--
			}
			break
		}
	}
	return true
}

fn is_monotonic(list []int) bool {
	for i in 1 .. list.len {
		if list[i] < list[i - 1] {
			return false
		}
	}
	return true
}

fn show(a []int) string {
	return '[' + a.map(it.str()).join(', ') + ']'
}

fn partitions(sizes []int) {
	println('\npartitions(${show(sizes)}) -> \n')
	mut total := 0
	for s in sizes {
		total += s
	}
	mut perm := []int{len: total, init: index + 1}

	for {
		mut partition := []string{}
		mut sum := 0
		mut is_valid := true
		for size in sizes {
			sl := perm[sum..sum + size]
			if !is_monotonic(sl) {
				is_valid = false
				break
			}
			partition << show(sl)
			sum += size
		}
		if is_valid {
			println('    [' + partition.join(', ') + ']')
		}
		if !next_perm(mut perm) {
			break
		}
	}
}

fn main() {
	println('Tests of the partitions function:')
	partitions([2, 0, 2])
	partitions([1, 1, 1])
}
