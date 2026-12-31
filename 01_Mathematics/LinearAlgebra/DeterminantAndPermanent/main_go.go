// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (the four matrices of main_py.py) and its output format; the RC permute package is not available, so iter below is a small local replacement (lexicographic order, sign by inversions). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strconv"
)

// iter replaces permute.Iter: each call rearranges p into the next permutation and returns its sign,
// and returns 0 once all of them have been seen. The first call returns the identity.
func iter(p []int) func() int {
	first := true
	return func() int {
		if first {
			first = false
		} else {
			i := len(p) - 2
			for i >= 0 && p[i] > p[i+1] {
				i--
			}
			if i < 0 {
				return 0
			}
			j := len(p) - 1
			for p[j] < p[i] {
				j--
			}
			p[i], p[j] = p[j], p[i]
			for a, b := i+1, len(p)-1; a < b; a, b = a+1, b-1 {
				p[a], p[b] = p[b], p[a]
			}
		}
		inv := 0
		for a := range p {
			for b := a + 1; b < len(p); b++ {
				if p[a] > p[b] {
					inv++
				}
			}
		}
		if inv%2 == 0 {
			return 1
		}
		return -1
	}
}

func determinant(m [][]float64) (d float64) {
	p := make([]int, len(m))
	for i := range p {
		p[i] = i
	}
	it := iter(p)
	for s := it(); s != 0; s = it() {
		pr := 1.
		for i, σ := range p {
			pr *= m[i][σ]
		}
		d += float64(s) * pr
	}
	return
}

func permanent(m [][]float64) (d float64) {
	p := make([]int, len(m))
	for i := range p {
		p[i] = i
	}
	it := iter(p)
	for s := it(); s != 0; s = it() {
		pr := 1.
		for i, σ := range p {
			pr *= m[i][σ]
		}
		d += pr
	}
	return
}

var m1 = [][]float64{
	{1}}

var m2 = [][]float64{
	{1, 2},
	{3, 4}}

var m3 = [][]float64{
	{2, 9, 4},
	{7, 5, 3},
	{6, 1, 8}}

var m4 = [][]float64{
	{1, 2, 3, 4},
	{4, 5, 6, 7},
	{7, 8, 9, 10},
	{10, 11, 12, 13}}

// whole numbers print with ".0", as Python prints a float
func fmtf(x float64) string {
	s := strconv.FormatFloat(x, 'f', -1, 64)
	for _, c := range s {
		if c == '.' {
			return s
		}
	}
	return s + ".0"
}

func main() {
	for _, m := range [][][]float64{m1, m2, m3, m4} {
		fmt.Printf("m%d -> \n", len(m))
		fmt.Printf("  determinant = %s\n", fmtf(determinant(m)))
		fmt.Printf("  permanent   = %s\n\n", fmtf(permanent(m)))
	}
}
