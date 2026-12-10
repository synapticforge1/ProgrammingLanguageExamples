// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"
import "core:strings"

disjoint_slice_sort :: proc(m, n: []string) -> []string {
	used := make([]bool, len(m))
	defer delete(used)
	ind := make([dynamic]int)
	defer delete(ind)
	for nw in n {
		for mw, i in m {
			if used[i] || mw != nw {
				continue
			}
			used[i] = true
			append(&ind, i)
			break
		}
	}
	// the chosen positions in ascending order take the items in N's order
	res := slice.clone(m)
	slice.sort(ind[:])
	for pos, k in ind {
		res[pos] = n[k]
	}
	return res
}

// whitespace-separated words if the text has a space, else single characters
toks :: proc(s: string) -> []string {
	if strings.contains(s, " ") {
		return strings.fields(s)
	}
	r := make([]string, len(s))
	for i in 0 ..< len(s) {
		r[i] = s[i:i + 1]
	}
	return r
}

main :: proc() {
	cases := [?][2]string{
		{"the cat sat on the mat", "mat cat"},
		{"the cat sat on the mat", "cat mat"},
		{"ABCABCABC", "CACA"},
		{"ABCABDABE", "EADA"},
		{"AB", "B"},
		{"AB", "BA"},
		{"ABBA", "BA"},
		{"", ""},
		{"A", "A"},
		{"AB", ""},
		{"ABBA", "AB"},
		{"ABAB", "AB"},
		{"ABAB", "BABA"},
		{"ABCCBA", "ACAC"},
		{"ABCCBA", "CACA"},
	}
	for c in cases {
		m, n := toks(c[0]), toks(c[1])
		a := fmt.tprintf("'%s'", strings.join(m, " "))
		b := fmt.tprintf("'%s'", strings.join(n, " "))
		mp := strings.join(disjoint_slice_sort(m, n), " ")
		fmt.printf("Data M: %-24s Order N: %-9s -> M' '%s'\n", a, b, mp)
	}
}
