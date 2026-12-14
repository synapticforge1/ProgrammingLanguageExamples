// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
package main

import "core:fmt"

Node :: struct {
	left, right: ^Node,
	freq:        int,
	c:           u8,
	key:         u8, // first symbol of the subtree: the tie-break
}

pool: [256]Node
qqq: [256]^Node
n_nodes := 0
qend := 1 // the queue uses qqq[1 .. qend - 1]
code: [128]string
freq: [128]int

new_node :: proc(f: int, c: u8, a, b: ^Node) -> ^Node {
	n := &pool[n_nodes]
	n_nodes += 1
	if f != 0 {
		n.c = c
		n.freq = f
		n.key = c
	} else {
		n.left = a
		n.right = b
		n.freq = a.freq + b.freq
		n.key = a.key
	}
	return n
}

less :: proc(a, b: ^Node) -> bool {
	return a.freq < b.freq || (a.freq == b.freq && a.key < b.key)
}

// priority queue
qinsert :: proc(n: ^Node) {
	i := qend
	qend += 1
	for i / 2 != 0 {
		j := i / 2
		if !less(n, qqq[j]) {break}
		qqq[i] = qqq[j]
		i = j
	}
	qqq[i] = n
}

qremove :: proc() -> ^Node {
	i := 1
	n := qqq[1]
	qend -= 1
	last := qqq[qend]
	for i * 2 < qend {
		l := i * 2
		if l + 1 < qend && less(qqq[l + 1], qqq[l]) {l += 1}
		if !less(qqq[l], last) {break}
		qqq[i] = qqq[l]
		i = l
	}
	qqq[i] = last
	return n
}

// walk the tree and put 0s and 1s
build_code :: proc(n: ^Node, s: string) {
	if n.c != 0 {
		code[n.c] = s
		return
	}
	build_code(n.left, fmt.aprintf("%s0", s))
	build_code(n.right, fmt.aprintf("%s1", s))
}

main :: proc() {
	text := "this is an example for huffman encoding"
	for ch in transmute([]u8)text {
		freq[ch] += 1
	}

	for i in 0 ..< 128 {
		if freq[i] != 0 {qinsert(new_node(freq[i], u8(i), nil, nil))}
	}
	for qend > 2 {
		lo := qremove()
		hi := qremove()
		qinsert(new_node(0, 0, lo, hi))
	}
	build_code(qqq[1], "")

	// shortest code first, then by symbol
	fmt.println("Symbol\tWeight\tHuffman Code")
	for length in 1 ..< 16 {
		for i in 0 ..< 128 {
			if freq[i] != 0 && len(code[i]) == length {
				fmt.printf("%c\t\t%d\t\t%s\n", i, freq[i], code[i])
			}
		}
	}
}
