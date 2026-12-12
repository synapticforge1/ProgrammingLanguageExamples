// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

cartesian_product :: proc(lists: [][]int) -> [dynamic][dynamic]int {
	res: [dynamic][dynamic]int
	if len(lists) == 0 {
		return res
	}
	for i in lists[0] {
		t: [dynamic]int
		append(&t, i)
		append(&res, t)
	}
	for l in lists[1:] {
		tmp: [dynamic][dynamic]int
		for r in res {
			for el in l {
				t: [dynamic]int
				append(&t, ..r[:])
				append(&t, el)
				append(&tmp, t)
			}
		}
		res = tmp
	}
	return res
}

show :: proc(sb: ^strings.Builder, l: []int) {
	strings.write_string(sb, "[")
	for v, i in l {
		if i > 0 {
			strings.write_string(sb, ", ")
		}
		fmt.sbprint(sb, v)
	}
	strings.write_string(sb, "]")
}

main :: proc() {
	cases := [][][]int{
		{{1, 2}, {3, 4}},
		{{3, 4}, {1, 2}},
		{{1, 2}, {}},
		{{}, {1, 2}},
		{{1776, 1789}, {7, 12}, {4, 14, 23}, {0, 1}},
		{{1, 2, 3}, {30}, {500, 100}},
		{{1, 2, 3}, {}, {500, 100}},
	}
	for c in cases {
		sb: strings.Builder
		for l, i in c {
			if i > 0 {
				strings.write_string(&sb, " x ")
			}
			show(&sb, l)
		}
		strings.write_string(&sb, "\n[")
		prod := cartesian_product(c)
		for t, i in prod {
			if i > 0 {
				strings.write_string(&sb, ", ")
			}
			show(&sb, t[:])
		}
		strings.write_string(&sb, "]\n")
		fmt.println(strings.to_string(sb))
	}
}
