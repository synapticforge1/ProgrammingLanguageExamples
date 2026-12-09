// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn sort_disjoint(mut values []int, indices []int) {
	mut idx := indices.clone()
	idx.sort()
	mut sub := idx.map(values[it])
	sub.sort()
	for k, i in idx {
		values[i] = sub[k]
	}
}

fn main() {
	mut values := [7, 6, 5, 4, 3, 2, 1, 0]
	sort_disjoint(mut values, [6, 1, 7])
	println('[' + values.map(it.str()).join(', ') + ']')
}
