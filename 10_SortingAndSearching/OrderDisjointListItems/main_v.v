// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn toks(s string) []string {
	if s.contains(' ') {
		return s.split(' ').filter(it != '')
	}
	mut r := []string{}
	for c in s {
		r << c.ascii_str()
	}
	return r
}

fn pad(s string, n int) string {
	if s.len >= n {
		return s
	}
	return s + ' '.repeat(n - s.len)
}

fn order_disjoint(mut data []string, items []string) {
	mut used := []bool{len: data.len}
	mut idx := []int{}
	for it in items {
		for j in 0 .. data.len {
			if !used[j] && data[j] == it {
				used[j] = true
				idx << j
				break
			}
		}
	}
	idx.sort()
	for i, j in idx {
		data[j] = items[i]
	}
}

fn main() {
	cases := [
		['the cat sat on the mat', 'mat cat'],
		['the cat sat on the mat', 'cat mat'],
		['ABCABCABC', 'CACA'],
		['ABCABDABE', 'EADA'],
		['AB', 'B'],
		['AB', 'BA'],
		['ABBA', 'BA'],
		['', ''],
		['A', 'A'],
		['AB', ''],
		['ABBA', 'AB'],
		['ABAB', 'AB'],
		['ABAB', 'BABA'],
		['ABCCBA', 'ACAC'],
		['ABCCBA', 'CACA'],
	]
	for c in cases {
		mut d := toks(c[0])
		it := toks(c[1])
		a := pad("'" + d.join(' ') + "'", 24)
		b := pad("'" + it.join(' ') + "'", 9)
		order_disjoint(mut d, it)
		println("Data M: ${a} Order N: ${b} -> M' '${d.join(' ')}'")
	}
}
