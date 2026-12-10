// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn cartesian_product(lists [][]int) [][]int {
	mut res := [][]int{}
	if lists.len == 0 {
		return res
	}
	for i in lists[0] {
		res << [i]
	}
	for l in lists[1..] {
		mut tmp := [][]int{}
		for r in res {
			for el in l {
				mut tmp_el := r.clone()
				tmp_el << el
				tmp << tmp_el
			}
		}
		res = tmp.clone()
	}
	return res
}

fn main() {
	cases := [
		[[1, 2], [3, 4]],
		[[3, 4], [1, 2]],
		[[1, 2], []int{}],
		[[]int{}, [1, 2]],
		[[1776, 1789], [7, 12], [4, 14, 23], [0, 1]],
		[[1, 2, 3], [30], [500, 100]],
		[[1, 2, 3], []int{}, [500, 100]],
	]
	for c in cases {
		println(c.map(it.str()).join(' x '))
		println(cartesian_product(c).str())
		println('')
	}
}
