// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn cmp(a []int, b []int) int {
	n := if a.len < b.len { a.len } else { b.len }
	for i in 0 .. n {
		if a[i] != b[i] {
			return if a[i] > b[i] { 1 } else { -1 }
		}
	}
	if a.len == b.len {
		return 0
	}
	return if a.len > b.len { 1 } else { -1 }
}

fn main() {
	lists := [
		[1, 2, 3, 4, 5],
		[1, 2, 1, 5, 2, 2],
		[1, 2, 1, 5, 2],
		[1, 2, 1, 5, 2],
		[1, 2, 1, 3, 2],
		[1, 2, 0, 4, 4, 0, 0, 0],
		[1, 2, 0, 4, 4, 1, 0, 0],
	]
	for i, l in lists {
		println('list${i + 1} : [${l.map(it.str()).join(', ')}]')
	}
	println('')
	for i in 0 .. lists.len - 1 {
		gt := cmp(lists[i], lists[i + 1]) > 0
		println('list${i + 1} > list${i + 2} = ${if gt { 'True' } else { 'False' }}')
	}
}
