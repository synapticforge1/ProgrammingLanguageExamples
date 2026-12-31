// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (the Rosetta Code Go solution scans every number and prints one list, not the per-length lines of the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"sort"
	"strconv"
	"strings"
)

type Narcissistics struct {
	maxLen  int
	power   [10]int
	dsum    []int
	count   [10]int
	length  int
	results []int
}

func newNarcissistics(maxLen int) *Narcissistics {
	return &Narcissistics{maxLen: maxLen, dsum: make([]int, maxLen+1)}
}

func (n *Narcissistics) checkPerm() {
	var out [10]int
	s := strconv.Itoa(n.dsum[0])
	for _, d := range s {
		c := int(d - '0')
		out[c]++
		if out[c] > n.count[c] {
			return
		}
	}
	if len(s) == n.length {
		n.results = append(n.results, n.dsum[0])
	}
}

func (n *Narcissistics) narc2(pos, d int) {
	if pos == 0 {
		n.checkPerm()
		return
	}
	for {
		n.dsum[pos-1] = n.dsum[pos] + n.power[d]
		n.count[d]++
		n.narc2(pos-1, d)
		n.count[d]--
		if d == 0 {
			break
		}
		d--
	}
}

func (n *Narcissistics) show(k int) {
	n.length = k
	n.results = n.results[:0]
	for i := range n.power {
		p := 1
		for j := 0; j < k; j++ {
			p *= i
		}
		n.power[i] = p
	}
	n.dsum[k] = 0
	n.narc2(k, 9)
	sort.Ints(n.results)
	var sb strings.Builder
	sb.WriteString(fmt.Sprintf("length %d: ", k))
	for _, r := range n.results {
		sb.WriteString(strconv.Itoa(r) + " ")
	}
	fmt.Println(sb.String())
}

func main() {
	narc := newNarcissistics(8)
	for i := 1; i <= narc.maxLen; i++ {
		narc.show(i)
	}
}
