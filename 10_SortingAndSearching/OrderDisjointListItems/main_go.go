// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"sort"
	"strings"
)

type indexSort struct {
	val sort.Interface
	ind []int
}

func (s indexSort) Len() int           { return len(s.ind) }
func (s indexSort) Less(i, j int) bool { return s.ind[i] < s.ind[j] }
func (s indexSort) Swap(i, j int) {
	s.val.Swap(s.ind[i], s.ind[j])
	s.ind[i], s.ind[j] = s.ind[j], s.ind[i]
}

func disjointSliceSort(m, n []string) []string {
	s := indexSort{sort.StringSlice(m), make([]int, 0, len(n))}
	used := make(map[int]bool)
	for _, nw := range n {
		for i, mw := range m {
			if used[i] || mw != nw {
				continue
			}
			used[i] = true
			s.ind = append(s.ind, i)
			break
		}
	}
	sort.Sort(s)
	return s.val.(sort.StringSlice)
}

// whitespace-separated words if the text has a space, else single characters
func toks(s string) []string {
	if strings.Contains(s, " ") {
		return strings.Fields(s)
	}
	r := []string{}
	for _, c := range s {
		r = append(r, string(c))
	}
	return r
}

func main() {
	for _, data := range []struct{ m, n string }{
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
	} {
		m, n := toks(data.m), toks(data.n)
		a := "'" + strings.Join(m, " ") + "'"
		b := "'" + strings.Join(n, " ") + "'"
		mp := strings.Join(disjointSliceSort(m, n), " ")
		fmt.Printf("Data M: %-24s Order N: %-9s -> M' '%s'\n", a, b, mp)
	}
}
