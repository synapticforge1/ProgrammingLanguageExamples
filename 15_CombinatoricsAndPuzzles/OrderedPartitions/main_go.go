// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"slices"
	"strings"
)

func gen_part(n, res []int, pos int, out *[][][]int) {
	if pos == len(res) {
		x := make([][]int, len(n))
		for i, c := range res {
			x[c] = append(x[c], i+1)
		}

		*out = append(*out, x)
		return
	}

	for i := range n {
		if n[i] == 0 {
			continue
		}
		n[i], res[pos] = n[i]-1, i
		gen_part(n, res, pos+1, out)
		n[i]++
	}
}

func show(p [][]int) string {
	blocks := make([]string, len(p))
	for i, b := range p {
		items := make([]string, len(b))
		for j, v := range b {
			items[j] = fmt.Sprint(v)
		}
		blocks[i] = "[" + strings.Join(items, ", ") + "]"
	}
	return "[" + strings.Join(blocks, ", ") + "]"
}

func ordered_part(n_parts []int) {
	items := make([]string, len(n_parts))
	for i, c := range n_parts {
		items[i] = fmt.Sprint(c)
	}
	fmt.Printf("\npartitions([%s]) -> \n\n", strings.Join(items, ", "))

	sum := 0
	for _, c := range n_parts {
		sum += c
	}

	var out [][][]int
	gen_part(n_parts, make([]int, sum), 0, &out)
	// the task lists the partitions in lexicographic order
	slices.SortFunc(out, func(a, b [][]int) int { return slices.CompareFunc(a, b, slices.Compare) })
	for _, p := range out {
		fmt.Println("    " + show(p))
	}
}

func main() {
	fmt.Println("Tests of the partitions function:")
	ordered_part([]int{2, 0, 2})
	ordered_part([]int{1, 1, 1})
}
