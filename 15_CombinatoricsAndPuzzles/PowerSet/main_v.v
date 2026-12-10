// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Transliterated from main_py.py (Rosetta Code has no V solution; its V section is Joy code). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn repr(x []int) string {
	mut parts := []string{}
	for v in x {
		parts << v.str()
	}
	return '[' + parts.join(', ') + ']'
}

fn repr_all(r [][]int) string {
	mut parts := []string{}
	for x in r {
		parts << repr(x)
	}
	return '[' + parts.join(', ') + ']'
}

fn powersetlist(s []int) [][]int {
	mut r := [][]int{}
	r << []int{}
	for e in s {
		println('r: ${repr_all(r):-55s} e: ${e}')
		n := r.len
		for i in 0 .. n {
			mut x := r[i].clone()
			x << e
			r << x
		}
	}
	return r
}

fn main() {
	s := [0, 1, 2, 3]
	r := powersetlist(s)
	println('\npowersetlist(${repr(s)}) =\n  ${repr_all(r)}')
}
