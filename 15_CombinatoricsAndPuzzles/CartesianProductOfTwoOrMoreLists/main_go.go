// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

func cartN(a ...[]int) [][]int {
	c := 1
	for _, a := range a {
		c *= len(a)
	}
	if c == 0 {
		return nil
	}
	p := make([][]int, c)
	b := make([]int, c*len(a))
	n := make([]int, len(a))
	s := 0
	for i := range p {
		e := s + len(a)
		pi := b[s:e]
		p[i] = pi
		s = e
		for j, n := range n {
			pi[j] = a[j][n]
		}
		for j := len(n) - 1; j >= 0; j-- {
			n[j]++
			if n[j] < len(a[j]) {
				break
			}
			n[j] = 0
		}
	}
	return p
}

// show prints a list as [1, 2] (Go's default is [1 2]).
func show(l []int) string {
	parts := make([]string, len(l))
	for i, v := range l {
		parts[i] = fmt.Sprint(v)
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

func main() {
	cases := [][][]int{
		{{1, 2}, {3, 4}},
		{{3, 4}, {1, 2}},
		{{1, 2}, nil},
		{nil, {1, 2}},
		{{1776, 1789}, {7, 12}, {4, 14, 23}, {0, 1}},
		{{1, 2, 3}, {30}, {500, 100}},
		{{1, 2, 3}, {}, {500, 100}},
	}
	for _, c := range cases {
		in := make([]string, len(c))
		for i, l := range c {
			in[i] = show(l)
		}
		out := []string{}
		for _, p := range cartN(c...) {
			out = append(out, show(p))
		}
		fmt.Printf("%s\n[%s]\n\n", strings.Join(in, " x "), strings.Join(out, ", "))
	}
}
