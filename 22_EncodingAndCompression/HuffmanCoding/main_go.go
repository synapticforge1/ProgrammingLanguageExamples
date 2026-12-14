// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
package main

import (
	"container/heap"
	"fmt"
	"sort"
)

type HuffmanTree interface {
	Freq() int
	Key() rune
}

type HuffmanLeaf struct {
	freq  int
	value rune
}

type HuffmanNode struct {
	freq        int
	key         rune // first symbol of the subtree: the tie-break
	left, right HuffmanTree
}

func (self HuffmanLeaf) Freq() int {
	return self.freq
}

func (self HuffmanLeaf) Key() rune {
	return self.value
}

func (self HuffmanNode) Freq() int {
	return self.freq
}

func (self HuffmanNode) Key() rune {
	return self.key
}

type treeHeap []HuffmanTree

func (th treeHeap) Len() int { return len(th) }
func (th treeHeap) Less(i, j int) bool {
	if th[i].Freq() != th[j].Freq() {
		return th[i].Freq() < th[j].Freq()
	}
	return th[i].Key() < th[j].Key()
}
func (th *treeHeap) Push(ele interface{}) {
	*th = append(*th, ele.(HuffmanTree))
}
func (th *treeHeap) Pop() (popped interface{}) {
	popped = (*th)[len(*th)-1]
	*th = (*th)[:len(*th)-1]
	return
}
func (th treeHeap) Swap(i, j int) { th[i], th[j] = th[j], th[i] }

func buildTree(symFreqs map[rune]int) HuffmanTree {
	var trees treeHeap
	for c, f := range symFreqs {
		trees = append(trees, HuffmanLeaf{f, c})
	}
	heap.Init(&trees)
	for trees.Len() > 1 {
		// two trees with least frequency
		a := heap.Pop(&trees).(HuffmanTree)
		b := heap.Pop(&trees).(HuffmanTree)

		// put into new node and re-insert into queue
		heap.Push(&trees, HuffmanNode{a.Freq() + b.Freq(), a.Key(), a, b})
	}
	return heap.Pop(&trees).(HuffmanTree)
}

type entry struct {
	sym  rune
	freq int
	code string
}

func collectCodes(tree HuffmanTree, prefix []byte, out *[]entry) {
	switch i := tree.(type) {
	case HuffmanLeaf:
		// record symbol, frequency, and code for this
		// leaf (which is just the prefix)
		*out = append(*out, entry{i.value, i.freq, string(prefix)})
	case HuffmanNode:
		// traverse left
		prefix = append(prefix, '0')
		collectCodes(i.left, prefix, out)
		prefix = prefix[:len(prefix)-1]

		// traverse right
		prefix = append(prefix, '1')
		collectCodes(i.right, prefix, out)
		prefix = prefix[:len(prefix)-1]
	}
}

func main() {
	test := "this is an example for huffman encoding"

	symFreqs := make(map[rune]int)
	// read each symbol and record the frequencies
	for _, c := range test {
		symFreqs[c]++
	}

	// build tree
	tree := buildTree(symFreqs)

	// collect the codes, shortest first, then by symbol
	var table []entry
	collectCodes(tree, []byte{}, &table)
	sort.Slice(table, func(i, j int) bool {
		if len(table[i].code) != len(table[j].code) {
			return len(table[i].code) < len(table[j].code)
		}
		return table[i].sym < table[j].sym
	})

	// print out results
	fmt.Println("Symbol\tWeight\tHuffman Code")
	for _, e := range table {
		fmt.Printf("%c\t\t%d\t\t%s\n", e.sym, e.freq, e.code)
	}
}
